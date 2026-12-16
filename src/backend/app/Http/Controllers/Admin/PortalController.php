<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Antrean;
use App\Models\ChatLog;
use App\Models\Intent;
use App\Models\KnowledgeResponse;
use App\Models\Konsultasi;
use App\Models\User;
use Illuminate\Http\Request;

class PortalController extends Controller
{
    public function dashboard(Request $request)
    {
        $query = Antrean::with('user')->orderBy('nomor_antrean');

        if ($request->filled('status') && $request->status !== 'Semua') {
            $query->where('status_kehadiran', $request->status);
        }
        if ($request->filled('poli') && $request->poli !== 'Semua') {
            $query->where('poli', $request->poli);
        }
        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('nomor_antrean', 'like', "%$s%")
                  ->orWhereHas('user', fn($u) => $u->where('name', 'like', "%$s%")->orWhere('nik', 'like', "%$s%"));
            });
        }

        $antreans = $query->get();
        $selected = $request->filled('selected')
            ? Antrean::with('user')->find($request->selected)
            : $antreans->first();

        $stats = [
            'total' => Antrean::count(),
            'menunggu' => Antrean::where('status_kehadiran', 'Hadir')->count(),
            'belum_hadir' => Antrean::where('status_kehadiran', 'Belum hadir')->count(),
            'selesai' => Antrean::where('status_kehadiran', 'Selesai')->count(),
        ];

        return view('admin.dashboard', compact('antreans', 'selected', 'stats'));
    }

    public function updateStatusAntrean(Request $request, $id)
    {
        $antrean = Antrean::findOrFail($id);
        $antrean->update(['status_kehadiran' => $request->status_kehadiran]);

        return back()->with('success', "Status antrean {$antrean->nomor_antrean} diperbarui menjadi {$request->status_kehadiran}.");
    }

    public function knowledge(Request $request)
    {
        $query = Intent::with('response')->orderBy('kode_intent');
        if ($request->filled('search')) {
            $s = $request->search;
            $query->where('nama_layanan', 'like', "%$s%")->orWhere('kode_intent', 'like', "%$s%");
        }
        $intents = $query->get();

        return view('admin.knowledge', compact('intents'));
    }

    public function storeKnowledge(Request $request)
    {
        $request->merge([
            'kode_intent' => trim((string) $request->kode_intent),
            'nama_layanan' => trim((string) $request->nama_layanan),
            'deskripsi_singkat' => trim((string) $request->deskripsi_singkat),
            'keywords' => trim((string) $request->keywords),
            'teks_jawaban' => trim((string) $request->teks_jawaban),
        ]);

        $request->validate([
            'kode_intent' => 'required|string|unique:intents,kode_intent',
            'nama_layanan' => 'required|string',
            'deskripsi_singkat' => 'nullable|string',
            'keywords' => 'required|string',
            'teks_jawaban' => 'required|string',
        ], [
            'kode_intent.required' => 'Kode intent wajib diisi dan tidak boleh kosong.',
            'kode_intent.unique' => 'Kode intent sudah terdaftar di sistem.',
            'nama_layanan.required' => 'Nama topik layanan wajib diisi dan tidak boleh kosong.',
            'keywords.required' => 'Kata kunci pemisah koma wajib diisi dan tidak boleh kosong.',
            'teks_jawaban.required' => 'Teks jawaban resmi wajib diisi dan tidak boleh kosong.',
        ]);

        $intent = Intent::create($request->only(['kode_intent', 'nama_layanan', 'deskripsi_singkat', 'keywords']));

        KnowledgeResponse::create([
            'id_intent' => $intent->id_intent,
            'id_admin' => auth()->id() ?? User::where('role', 'petugas')->first()?->id,
            'teks_jawaban' => $request->teks_jawaban,
            'tanggal_verifikasi' => now()->toDateString(),
        ]);

        return back()->with('success', 'Topik Knowledge Base berhasil ditambahkan.');
    }

    public function updateKnowledge(Request $request, $id)
    {
        $request->merge([
            'nama_layanan' => trim((string) $request->nama_layanan),
            'deskripsi_singkat' => trim((string) $request->deskripsi_singkat),
            'keywords' => trim((string) $request->keywords),
            'teks_jawaban' => trim((string) $request->teks_jawaban),
        ]);

        $request->validate([
            'nama_layanan' => 'required|string',
            'deskripsi_singkat' => 'nullable|string',
            'keywords' => 'required|string',
            'teks_jawaban' => 'required|string',
        ], [
            'nama_layanan.required' => 'Nama topik layanan tidak boleh kosong.',
            'keywords.required' => 'Kata kunci tidak boleh kosong.',
            'teks_jawaban.required' => 'Teks jawaban resmi tidak boleh kosong.',
        ]);

        $intent = Intent::findOrFail($id);
        $intent->update($request->only(['nama_layanan', 'deskripsi_singkat', 'keywords']));
        $intent->response()->updateOrCreate(
            ['id_intent' => $intent->id_intent],
            ['teks_jawaban' => $request->teks_jawaban, 'tanggal_verifikasi' => now()->toDateString()]
        );

        return back()->with('success', "Topik {$intent->kode_intent} berhasil diperbarui.");
    }

    public function destroyKnowledge($id)
    {
        Intent::findOrFail($id)->delete();
        return back()->with('success', 'Topik Knowledge Base dihapus.');
    }

    public function chatLogs(Request $request)
    {
        $query = ChatLog::with('user')->latest();
        if ($request->filled('status') && $request->status !== 'Semua') {
            $query->where('status_respon', $request->status);
        }
        $logs = $query->get();

        return view('admin.chat_logs', compact('logs'));
    }

    public function pasien()
    {
        $pasiens = User::where('role', 'pasien')->withCount('antreans')->latest()->get();
        return view('admin.pasien', compact('pasiens'));
    }

    public function konsultasi()
    {
        $konsultasis = Konsultasi::latest()->get();
        $users = User::whereIn('id', $konsultasis->pluck('id_user'))->get()->keyBy('id');

        foreach ($konsultasis as $item) {
            $item->pasien = $users->get($item->id_user);
        }

        return view('admin.konsultasi', compact('konsultasis'));
    }

    public function balasKonsultasi(Request $request, $id)
    {
        $request->validate(['tanggapan_dokter' => 'required|string']);

        $konsul = Konsultasi::findOrFail($id);
        $konsul->update([
            'tanggapan_dokter' => $request->tanggapan_dokter,
            'status' => 'Dijawab',
        ]);

        return back()->with('success', 'Tanggapan dokter berhasil dikirim ke pasien.');
    }
}