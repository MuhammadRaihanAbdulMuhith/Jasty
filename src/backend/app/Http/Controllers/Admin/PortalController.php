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
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\View;

class PortalController extends Controller
{
    public const PUSKESMAS_LIST = [
        'Puskesmas Putri Ayu',
        'Puskesmas Pakuan Baru',
        'Puskesmas Talang Bakung',
    ];

    private function resolveActivePuskesmas(Request $request): string
    {
        $requested = $request->input('puskesmas');
        if (is_string($requested) && in_array($requested, self::PUSKESMAS_LIST, true)) {
            $request->session()->put('admin_puskesmas', $requested);
        }

        $active = $request->session()->get('admin_puskesmas', self::PUSKESMAS_LIST[0]);
        if (!in_array($active, self::PUSKESMAS_LIST, true)) {
            $active = self::PUSKESMAS_LIST[0];
        }

        View::share([
            'puskesmasList' => self::PUSKESMAS_LIST,
            'activePuskesmas' => $active,
        ]);

        return $active;
    }

    public function switchPuskesmas(Request $request)
    {
        $data = $request->validate([
            'puskesmas' => 'required|in:' . implode(',', self::PUSKESMAS_LIST),
        ]);

        $request->session()->put('admin_puskesmas', $data['puskesmas']);

        $previousUrl = url()->previous();
        $parsedPath = parse_url($previousUrl, PHP_URL_PATH) ?: route('admin.dashboard', [], false);

        return redirect()->to($parsedPath . '?' . http_build_query(['puskesmas' => $data['puskesmas']]));
    }

    public function dashboard(Request $request)
    {
        $activePuskesmas = $this->resolveActivePuskesmas($request);
        $baseQuery = Antrean::where('puskesmas', $activePuskesmas);
        $query = Antrean::with('user')
            ->where('puskesmas', $activePuskesmas)
            ->orderBy('nomor_antrean');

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
                  ->orWhere('nama_pasien', 'like', "%$s%")
                  ->orWhereHas('user', fn($u) => $u->where('name', 'like', "%$s%")->orWhere('nik', 'like', "%$s%"));
            });
        }

        $antreans = $query->get();
        $selected = $request->filled('selected')
            ? Antrean::with('user')->where('puskesmas', $activePuskesmas)->find($request->selected)
            : null;
        $selected ??= $antreans->first();

        $stats = [
            'total' => (clone $baseQuery)->count(),
            'menunggu' => (clone $baseQuery)->where('status_kehadiran', 'Hadir')->count(),
            'belum_hadir' => (clone $baseQuery)->where('status_kehadiran', 'Belum hadir')->count(),
            'selesai' => (clone $baseQuery)->where('status_kehadiran', 'Selesai')->count(),
        ];

        return view('admin.dashboard', compact('antreans', 'selected', 'stats'));
    }

    public function updateStatusAntrean(Request $request, $id)
    {
        $activePuskesmas = $this->resolveActivePuskesmas($request);
        $antrean = Antrean::where('puskesmas', $activePuskesmas)->findOrFail($id);
        $antrean->update(['status_kehadiran' => $request->status_kehadiran]);

        return back()->with('success', "Status antrean {$antrean->nomor_antrean} diperbarui menjadi {$request->status_kehadiran}.");
    }

    public function knowledge(Request $request)
    {
        $this->resolveActivePuskesmas($request);
        $query = Intent::with('response')->orderBy('kode_intent');
        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('nama_layanan', 'like', "%$s%")
                  ->orWhere('kode_intent', 'like', "%$s%")
                  ->orWhere('keywords', 'like', "%$s%");
            });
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
        $this->resolveActivePuskesmas($request);
        $query = ChatLog::with('user')->latest();

        if ($request->filled('status') && $request->status !== 'Semua') {
            $query->where('status_respon', $request->status);
        }
        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('pesan_user', 'like', "%$s%")
                  ->orWhere('respon_bot', 'like', "%$s%");
            });
        }

        $logs = $query->get();

        return view('admin.chat_logs', compact('logs'));
    }

    public function pasien(Request $request)
    {
        $activePuskesmas = $this->resolveActivePuskesmas($request);
        $query = User::where('role', 'pasien')
            ->withCount(['antreans' => fn ($q) => $q->where('puskesmas', $activePuskesmas)])
            ->latest();

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%$s%")
                  ->orWhere('nik', 'like', "%$s%")
                  ->orWhere('email', 'like', "%$s%");
            });
        }

        $pasiens = $query->get();

        return view('admin.pasien', compact('pasiens'));
    }

    public function konsultasi(Request $request)
    {
        $activePuskesmas = $this->resolveActivePuskesmas($request);
        $query = Konsultasi::latest();

        if (Schema::hasColumn('konsultasis', 'puskesmas')) {
            $query->where(function ($q) use ($activePuskesmas) {
                $q->where('puskesmas', $activePuskesmas)
                  ->orWhereNull('puskesmas');
            });
        }

        $konsultasis = $query->get();
        $users = User::whereIn('id', $konsultasis->pluck('id_user')->filter())->get()->keyBy('id');

        foreach ($konsultasis as $item) {
            $item->pasien = $users->get($item->id_user);
        }

        return view('admin.konsultasi', compact('konsultasis'));
    }

    public function balasKonsultasi(Request $request, $id)
    {
        $this->resolveActivePuskesmas($request);
        $request->validate(['tanggapan_dokter' => 'required|string']);

        $konsul = Konsultasi::findOrFail($id);
        $konsul->update([
            'tanggapan_dokter' => $request->tanggapan_dokter,
            'status' => 'Dijawab',
        ]);

        return back()->with('success', 'Tanggapan dokter berhasil dikirim ke pasien.');
    }
}