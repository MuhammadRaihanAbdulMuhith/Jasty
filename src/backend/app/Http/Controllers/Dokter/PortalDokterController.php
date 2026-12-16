<?php

namespace App\Http\Controllers\Dokter;

use App\Http\Controllers\Controller;
use App\Models\Dokter;
use App\Models\Konsultasi;
use App\Models\Notifikasi;
use App\Models\PesanKonsultasi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class PortalDokterController extends Controller
{
    private function dokter(): Dokter
    {
        return Dokter::where('id_user', Auth::id())->firstOrFail();
    }

    // Hanya konsultasi milik dokter yang sedang login.
    private function milik($id): Konsultasi
    {
        return Konsultasi::with('user')->where('id_dokter', $this->dokter()->id_dokter)->findOrFail($id);
    }

    public function dashboard(Request $request)
    {
        return $this->daftar($request, 'aktif');
    }

    public function riwayat(Request $request)
    {
        return $this->daftar($request, 'riwayat');
    }

    private function daftar(Request $request, string $mode)
    {
        $dokter = $this->dokter();

        $query = Konsultasi::with('user')
            ->where('id_dokter', $dokter->id_dokter)
            ->withCount(['pesan as belum_dibaca' => fn ($p) => $p->where('dibaca', false)->where('peran_pengirim', 'pasien')]);

        if ($mode === 'aktif') {
            $query->whereIn('status_konsultasi', ['Menunggu', 'Diproses']);
        } else {
            $query->where('status_konsultasi', 'Selesai');
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($w) use ($s) {
                $w->where('keluhan', 'like', "%$s%")
                  ->orWhereHas('user', fn ($u) => $u->where('name', 'like', "%$s%"));
            });
        }

        $konsultasis = $query->latest()->get();

        $hitung = fn ($status) => Konsultasi::where('id_dokter', $dokter->id_dokter)->where('status_konsultasi', $status)->count();
        $stats = ['menunggu' => $hitung('Menunggu'), 'diproses' => $hitung('Diproses'), 'selesai' => $hitung('Selesai')];

        return view('dokter.index', compact('dokter', 'konsultasis', 'mode', 'stats'));
    }

    public function show($id)
    {
        $dokter = $this->dokter();
        $konsultasi = $this->milik($id);

        PesanKonsultasi::where('id_konsultasi', $konsultasi->id_konsultasi)
            ->where('peran_pengirim', 'pasien')->where('dibaca', false)->update(['dibaca' => true]);

        return view('dokter.detail', compact('dokter', 'konsultasi'));
    }

    // GET JSON: dipanggil berkala oleh halaman detail (polling)
    public function pesan(Request $request, $id)
    {
        $k = $this->milik($id);
        $after = (int) $request->query('after_id', 0);

        $data = PesanKonsultasi::with('pengirim')
            ->where('id_konsultasi', $k->id_konsultasi)
            ->where('id_pesan', '>', $after)
            ->orderBy('id_pesan')->get();

        PesanKonsultasi::where('id_konsultasi', $k->id_konsultasi)
            ->where('peran_pengirim', 'pasien')->where('dibaca', false)->update(['dibaca' => true]);

        return response()->json(['status' => true, 'data' => $data->map(fn ($p) => $p->format())->values()]);
    }

    public function kirimPesan(Request $request, $id)
    {
        $k = $this->milik($id);

        if ($k->status_konsultasi === 'Selesai') {
            return response()->json(['status' => false, 'message' => 'Konsultasi sudah selesai. Ubah status untuk melanjutkan chat.'], 422);
        }

        $data = $request->validate(['isi' => 'required|string|max:2000']);

        $pesan = PesanKonsultasi::create([
            'id_konsultasi' => $k->id_konsultasi,
            'id_pengirim' => Auth::id(),
            'peran_pengirim' => 'nakes',
            'isi' => trim($data['isi']),
        ]);

        if ($k->status_konsultasi === 'Menunggu') {
            $k->update(['status_konsultasi' => 'Diproses']);
        }

        Notifikasi::kirim($k->id_user, 'Pesan baru dari dokter', Str::limit($pesan->isi, 80), $k->id_konsultasi);

        return response()->json(['status' => true, 'data' => $pesan->load('pengirim')->format()], 201);
    }

    // Tanggapan Konsultasi (jawaban resmi dokter)
    public function tanggapan(Request $request, $id)
    {
        $k = $this->milik($id);
        $data = $request->validate(['tanggapan_dokter' => 'required|string|max:3000']);

        $k->update([
            'tanggapan_dokter' => $data['tanggapan_dokter'],
            'status' => 'Dijawab',
            'status_konsultasi' => $k->status_konsultasi === 'Menunggu' ? 'Diproses' : $k->status_konsultasi,
        ]);

        Notifikasi::kirim($k->id_user, 'Tanggapan dokter', 'Dokter memberikan tanggapan atas konsultasi Anda.', $k->id_konsultasi);

        return back()->with('success', 'Tanggapan berhasil disimpan dan dikirim ke pasien.');
    }

    // Perbarui Status Konsultasi
    public function status(Request $request, $id)
    {
        $k = $this->milik($id);
        $data = $request->validate(['status_konsultasi' => ['required', Rule::in(['Menunggu', 'Diproses', 'Selesai'])]]);

        $k->update(['status_konsultasi' => $data['status_konsultasi']]);

        Notifikasi::kirim($k->id_user, 'Status konsultasi diperbarui', 'Status konsultasi Anda sekarang: ' . $data['status_konsultasi'] . '.', $k->id_konsultasi);

        return back()->with('success', 'Status konsultasi diperbarui menjadi ' . $data['status_konsultasi'] . '.');
    }
}