<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Dokter;
use App\Models\JadwalPraktik;
use App\Models\Konsultasi;
use App\Models\Notifikasi;
use App\Models\PesanKonsultasi;
use App\Models\Poli;
use App\Models\User;
use App\Services\KlasifikasiKeluhanService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class KonsultasiApiController extends Controller
{
    private function pasien(Request $request): User
    {
        $user = $request->user();
        abort_if($user->role !== 'pasien', 403, 'Fitur ini hanya untuk pasien.');
        return $user;
    }

    private function milikSaya(Request $request, $id): Konsultasi
    {
        $user = $this->pasien($request);
        return Konsultasi::where('id_user', $user->id)->findOrFail($id);
    }

    private function fmt(Konsultasi $k): array
    {
        return [
            'id_konsultasi' => $k->id_konsultasi,
            'id_dokter' => $k->id_dokter,
            'poli' => $k->poli,
            'nama_dokter' => $k->nama_dokter,
            'keluhan' => $k->keluhan,
            'tanggapan_dokter' => $k->tanggapan_dokter,
            'status' => $k->status_konsultasi,
            'kategori_keluhan' => $k->kategori_keluhan,
            'belum_dibaca' => (int) ($k->belum_dibaca ?? 0),
            'dibuat' => $k->created_at->copy()->timezone('Asia/Jakarta')->format('d M Y H.i'),
        ];
    }

    private function fmtDokter(Dokter $d): array
    {
        $urut = array_flip(JadwalPraktik::HARI);
        $jadwal = $d->jadwals
            ->sortBy(fn ($j) => ($urut[$j->hari] ?? 9) . $j->jam_mulai)
            ->values()
            ->map(fn ($j) => ['hari' => $j->hari, 'jam_mulai' => $j->jam_mulai, 'jam_selesai' => $j->jam_selesai]);

        return [
            'id_dokter' => $d->id_dokter,
            'nama_dokter' => $d->nama_dokter,
            'spesialisasi' => $d->spesialisasi,
            'id_poli' => $d->id_poli,
            'nama_poli' => $d->poli->nama_poli ?? '',
            'jadwal' => $jadwal,
        ];
    }

    // GET /api/poli
    public function poli(Request $request)
    {
        $this->pasien($request);
        $data = Poli::orderBy('nama_poli')->get()->map(fn ($p) => [
            'id_poli' => $p->id_poli,
            'nama_poli' => $p->nama_poli,
            'deskripsi' => $p->deskripsi,
        ]);
        return response()->json(['status' => true, 'data' => $data]);
    }

    // GET /api/dokter?id_poli=1&q=rina   (pencarian dokter + jadwal praktik)
    public function dokter(Request $request)
    {
        $this->pasien($request);
        $query = Dokter::with(['poli', 'jadwals'])->orderBy('nama_dokter');

        if ($request->filled('id_poli')) {
            $query->where('id_poli', $request->id_poli);
        }
        if ($request->filled('q')) {
            $s = $request->q;
            $query->where(function ($w) use ($s) {
                $w->where('nama_dokter', 'like', "%$s%")->orWhere('spesialisasi', 'like', "%$s%");
            });
        }

        return response()->json(['status' => true, 'data' => $query->get()->map(fn ($d) => $this->fmtDokter($d))]);
    }

    // GET /api/konsultasi  (riwayat konsultasi milik pasien)
    public function index(Request $request)
    {
        $user = $this->pasien($request);
        $data = Konsultasi::where('id_user', $user->id)
            ->withCount(['pesan as belum_dibaca' => fn ($q) => $q->where('dibaca', false)->where('peran_pengirim', 'nakes')])
            ->latest()
            ->get()
            ->map(fn ($k) => $this->fmt($k));

        return response()->json(['status' => true, 'data' => $data]);
    }

    // POST /api/konsultasi  (form keluhan awal -> membuka konsultasi)
    public function store(Request $request)
    {
        $user = $this->pasien($request);
        $data = $request->validate([
            'id_dokter' => 'required|exists:dokters,id_dokter',
            'keluhan' => 'required|string|min:10|max:2000',
        ]);

        $dokter = Dokter::with('poli')->findOrFail($data['id_dokter']);
        $hasil = app(KlasifikasiKeluhanService::class)->klasifikasi($data['keluhan']);

        $konsul = DB::transaction(function () use ($user, $dokter, $data, $hasil) {
            $k = Konsultasi::create([
                'id_user' => $user->id,
                'id_dokter' => $dokter->id_dokter,
                'poli' => $dokter->poli->nama_poli ?? '-',
                'nama_dokter' => $dokter->nama_dokter,
                'keluhan' => $data['keluhan'],
                'tanggapan_dokter' => null,
                'status' => 'Menunggu',
                'status_konsultasi' => 'Menunggu',
                'kategori_keluhan' => $hasil['kategori'],
                'skor_kategori' => $hasil['skor'],
            ]);

            // Keluhan awal menjadi pesan pertama di ruang chat.
            PesanKonsultasi::create([
                'id_konsultasi' => $k->id_konsultasi,
                'id_pengirim' => $user->id,
                'peran_pengirim' => 'pasien',
                'isi' => $data['keluhan'],
            ]);

            return $k;
        });

        return response()->json(['status' => true, 'data' => $this->fmt($konsul)], 201);
    }

    // GET /api/konsultasi/{id}
    public function show(Request $request, $id)
    {
        $k = $this->milikSaya($request, $id);
        $pesan = PesanKonsultasi::with('pengirim')->where('id_konsultasi', $k->id_konsultasi)
            ->orderBy('id_pesan')->get()->map(fn ($p) => $p->format());

        return response()->json(['status' => true, 'data' => $this->fmt($k), 'pesan' => $pesan]);
    }

    // GET /api/konsultasi/{id}/pesan?after_id=0   (dipanggil berkala / polling)
    public function pesan(Request $request, $id)
    {
        $k = $this->milikSaya($request, $id);
        $after = (int) $request->query('after_id', 0);

        $data = PesanKonsultasi::with('pengirim')
            ->where('id_konsultasi', $k->id_konsultasi)
            ->where('id_pesan', '>', $after)
            ->orderBy('id_pesan')->get();

        PesanKonsultasi::where('id_konsultasi', $k->id_konsultasi)
            ->where('peran_pengirim', 'nakes')->where('dibaca', false)->update(['dibaca' => true]);

        return response()->json([
            'status' => true,
            'data' => $data->map(fn ($p) => $p->format())->values(),
            'konsultasi' => [
                'status' => $k->status_konsultasi,
                'tanggapan_dokter' => $k->tanggapan_dokter,
            ],
        ]);
    }

    // POST /api/konsultasi/{id}/pesan
    public function kirimPesan(Request $request, $id)
    {
        $user = $this->pasien($request);
        $k = $this->milikSaya($request, $id);

        if ($k->status_konsultasi === 'Selesai') {
            return response()->json(['status' => false, 'message' => 'Konsultasi sudah selesai.'], 422);
        }

        $data = $request->validate(['isi' => 'required|string|max:2000']);

        $pesan = PesanKonsultasi::create([
            'id_konsultasi' => $k->id_konsultasi,
            'id_pengirim' => $user->id,
            'peran_pengirim' => 'pasien',
            'isi' => trim($data['isi']),
        ]);

        return response()->json(['status' => true, 'data' => $pesan->load('pengirim')->format()], 201);
    }

    // GET /api/notifikasi
    public function notifikasi(Request $request)
    {
        $user = $this->pasien($request);
        $list = Notifikasi::where('id_user', $user->id)->latest()->limit(50)->get();

        return response()->json([
            'status' => true,
            'belum_dibaca' => $list->where('dibaca', false)->count(),
            'data' => $list->map(fn ($n) => [
                'id_notifikasi' => $n->id_notifikasi,
                'id_konsultasi' => $n->id_konsultasi,
                'judul' => $n->judul,
                'isi' => $n->isi,
                'dibaca' => (bool) $n->dibaca,
                'waktu' => $n->created_at->copy()->timezone('Asia/Jakarta')->format('d M H.i'),
            ])->values(),
        ]);
    }

    // POST /api/notifikasi/{id}/baca
    public function bacaNotifikasi(Request $request, $id)
    {
        $user = $this->pasien($request);
        Notifikasi::where('id_user', $user->id)->where('id_notifikasi', $id)->update(['dibaca' => true]);
        return response()->json(['status' => true]);
    }

    // POST /api/notifikasi/baca-semua
    public function bacaSemuaNotifikasi(Request $request)
    {
        $user = $this->pasien($request);
        Notifikasi::where('id_user', $user->id)->where('dibaca', false)->update(['dibaca' => true]);
        return response()->json(['status' => true]);
    }
}