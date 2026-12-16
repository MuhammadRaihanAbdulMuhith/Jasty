<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Antrean;
use App\Models\ChatLog;
use App\Models\Intent;
use App\Models\Konsultasi;
use App\Models\User;
use App\Models\PesanKonsultasi;
use App\Services\KlasifikasiKeluhan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;

class JastyApiController extends Controller
{
    public function register(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:100',
            'email' => 'required|email|unique:users,email',
            'nik' => 'nullable|string|max:16',
            'no_telepon' => 'nullable|string|max:15',
            'password' => 'required|string|min:8',
        ]);

        $user = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'nik' => $data['nik'] ?? '1571' . rand(100000000000, 999999999999),
            'no_telepon' => $data['no_telepon'] ?? '-',
            'password' => Hash::make($data['password']),
            'role' => 'pasien',
        ]);

        $token = $user->createToken('jasty-mobile')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => 'Registrasi berhasil',
            'token' => $token,
            'user' => $user,
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'status' => false,
                'message' => 'Email atau kata sandi tidak valid.',
            ], 401);
        }

        if ($user->role !== 'pasien') {
            return response()->json([
                'status' => false,
                'message' => 'Akun dokter dan petugas masuk melalui portal web JASTY, bukan aplikasi mobile.',
            ], 403);
        }

        $token = $user->createToken('jasty-mobile')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => 'Login berhasil',
            'token' => $token,
            'user' => $user,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();
        return response()->json(['status' => true, 'message' => 'Logout berhasil']);
    }

    // Ambil daftar Knowledge Base (untuk Accordion & Quick Reply di Flutter)
    public function getKnowledge()
    {
        $intents = Intent::with('response')->orderBy('kode_intent')->get()->map(function ($item) {
            return [
                'id_intent' => $item->id_intent,
                'kode_intent' => $item->kode_intent,
                'nama_layanan' => $item->nama_layanan,
                'deskripsi_singkat' => $item->deskripsi_singkat,
                'jawaban' => $item->response?->teks_jawaban ?? 'Informasi belum tersedia.',
            ];
        });

        return response()->json(['status' => true, 'data' => $intents]);
    }

    // Chatbot tanya jawab terintegrasi Python NLP + Multinomial Naive Bayes (dengan fallback keyword otomatis)
    public function askChatbot(Request $request)
    {
        $request->validate(['pesan' => 'required|string']);
        $rawPesan = trim($request->pesan);

        $kode = 'FALLBACK';
        $confidence = 0.0;
        $statusRespon = 'FALLBACK';
        $matchedIntent = null;

        try {
            $mlResponse = Http::timeout(3)->post('http://127.0.0.1:8001/predict', [
                'pesan' => $rawPesan,
            ]);

            if ($mlResponse->successful()) {
                $result = $mlResponse->json();
                $kode = $result['intent'] ?? 'FALLBACK';
                $confidence = (float) ($result['confidence_score'] ?? 0.0);
                $statusRespon = $result['status_respon'] ?? 'FALLBACK';

                if ($statusRespon === 'SUCCESS' && $kode !== 'FALLBACK') {
                    $matchedIntent = Intent::with('response')->where('kode_intent', $kode)->first();
                }
            }
        } catch (\Throwable $e) {
            // Cadangan keyword matching apabila service Python belum dijalankan
            $pesan = $this->normalizeText($rawPesan);
            $tokens = array_filter(explode(' ', $pesan));
            $bestScore = 0;

            foreach (Intent::with('response')->get() as $intent) {
                $keywords = array_filter(array_map(
                    fn ($kw) => $this->normalizeText((string) $kw),
                    explode(',', (string) $intent->keywords)
                ));

                $hits = 0;
                foreach ($keywords as $kw) {
                    if ($kw === '') {
                        continue;
                    }
                    if (str_contains($pesan, $kw) || in_array($kw, $tokens, true)) {
                        $hits++;
                    }
                }

                if ($hits > $bestScore) {
                    $bestScore = $hits;
                    $matchedIntent = $intent;
                }
            }

            if ($matchedIntent) {
                $kode = $matchedIntent->kode_intent;
                $confidence = min(0.95, 0.75 + ($bestScore * 0.05));
                $statusRespon = 'SUCCESS';
            }
        }

        if ($matchedIntent && $matchedIntent->response && $statusRespon === 'SUCCESS') {
            $reply = $matchedIntent->response->teks_jawaban;
        } else {
            $reply = 'Maaf, saya belum bisa memastikan informasi tersebut. Petugas kami siap membantu.';
            $kode = 'FALLBACK';
            $confidence = $confidence > 0 ? $confidence : 0.35;
            $statusRespon = 'FALLBACK';
        }

        $log = ChatLog::create([
            'id_user' => $request->user()->id,
            'pesan_pengguna' => $rawPesan,
            'balasan_bot' => $reply,
            'intent_terdeteksi' => $kode,
            'confidence_score' => $confidence,
            'status_respon' => $statusRespon,
        ]);

        return response()->json([
            'status' => true,
            'data' => [
                'id_log' => $log->id_log,
                'balasan' => $reply,
                'intent' => $kode,
                'confidence_score' => $confidence,
                'status_respon' => $statusRespon,
                'waktu' => $log->created_at->format('H.i'),
            ],
        ]);
    }

    private function normalizeText(string $text): string
    {
        $lower = mb_strtolower(trim($text));
        $noPunct = preg_replace('/[^\p{L}\p{N}\s]+/u', ' ', $lower) ?? $lower;
        return preg_replace('/\s+/u', ' ', trim($noPunct)) ?? trim($noPunct);
    }

    public function getChatHistory(Request $request)
    {
        $logs = ChatLog::where('id_user', $request->user()->id)
            ->orderBy('created_at', 'asc')
            ->get();

        return response()->json(['status' => true, 'data' => $logs]);
    }

    // Antrean Online (Tampil di Beranda Flutter & Bisa Ambil/Batalkan Antrean)
    public function getAntrean(Request $request)
    {
        $aktif = Antrean::where('id_user', $request->user()->id)
            ->whereIn('status_kehadiran', ['Belum hadir', 'Hadir'])
            ->latest()
            ->first();

        $riwayat = Antrean::where('id_user', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'status' => true,
            'antrean_aktif' => $aktif,
            'riwayat' => $riwayat,
        ]);
    }

    public function storeAntrean(Request $request)
    {
        $data = $request->validate([
            'nama_pasien' => 'nullable|string|max:100',
            'puskesmas' => 'required|in:Puskesmas Putri Ayu,Puskesmas Pakuan Baru,Puskesmas Talang Bakung',
            'poli' => 'required|in:Umum,Gigi,KIA,Imunisasi',
            'penjamin' => 'required|string',
            'tanggal_kunjungan' => 'required|date',
        ]);

        $prefix = match ($data['poli']) {
            'Umum' => 'A',
            'Gigi' => 'B',
            'KIA' => 'C',
            'Imunisasi' => 'D',
        };

        $urutan = Antrean::where('puskesmas', $data['puskesmas'])
            ->where('poli', $data['poli'])
            ->count() + 15;
        $nomor = $prefix . '-' . str_pad((string) $urutan, 3, '0', STR_PAD_LEFT);
        $namaPasien = isset($data['nama_pasien']) && trim($data['nama_pasien']) !== ''
            ? trim($data['nama_pasien'])
            : null;

        $antrean = Antrean::create([
            'id_user' => $request->user()->id,
            'nama_pasien' => $namaPasien,
            'nomor_antrean' => $nomor,
            'puskesmas' => $data['puskesmas'],
            'poli' => $data['poli'],
            'penjamin' => $data['penjamin'],
            'tanggal_kunjungan' => $data['tanggal_kunjungan'],
            'jam_estimasi' => '10.00',
            'status_kehadiran' => 'Belum hadir',
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Nomor antrean berhasil diterbitkan',
            'data' => $antrean,
        ], 201);
    }

    public function cancelAntrean(Request $request, $id)
    {
        $antrean = Antrean::where('id_user', $request->user()->id)->findOrFail($id);
        $antrean->update(['status_kehadiran' => 'Tidak hadir']);

        return response()->json(['status' => true, 'message' => 'Antrean dibatalkan']);
    }

    // Konsultasi Dokter
    public function getKonsultasi(Request $request)
    {
        $data = Konsultasi::where('id_user', $request->user()->id)->latest()->get();
        return response()->json(['status' => true, 'data' => $data]);
    }

        public function storeKonsultasi(Request $request)
    {
        $data = $request->validate([
            'poli' => 'required|string',
            'nama_dokter' => 'required|string',
            'keluhan' => 'required|string',
        ]);

        // 1. Simpan keluhan awal. Tidak ada balasan otomatis.
        $konsul = Konsultasi::create([
            'id_user' => $request->user()->id,
            'poli' => $data['poli'],
            'nama_dokter' => $data['nama_dokter'],
            'keluhan' => $data['keluhan'],
            'status' => 'Menunggu',
        ]);

        // 2. Klasifikasi keluhan awal dengan SVM (null jika model belum tersedia / teks ditolak).
        $kategori = KlasifikasiKeluhan::prediksi($data['keluhan']);
        if ($kategori) {
            $konsul->update([
                'kategori_keluhan' => $kategori,
                'waktu_klasifikasi' => now(),
            ]);
        }

        return response()->json(['status' => true, 'data' => $konsul->fresh()], 201);
    }

    private function konsultasiMilikUser(Request $request, $id): Konsultasi
    {
        return Konsultasi::where('id_user', $request->user()->id)->findOrFail($id);
    }

    public function getPesan(Request $request, $id)
    {
        $konsul = $this->konsultasiMilikUser($request, $id);

        return response()->json([
            'status' => true,
            'konsultasi_status' => $konsul->status,
            'data' => $konsul->pesan()->get(),
        ]);
    }

    public function storePesan(Request $request, $id)
    {
        $konsul = $this->konsultasiMilikUser($request, $id);
        $data = $request->validate(['isi_pesan' => 'required|string|max:2000']);

        if ($konsul->status === 'Selesai') {
            return response()->json([
                'status' => false,
                'message' => 'Konsultasi sudah diselesaikan oleh tenaga kesehatan.',
            ], 422);
        }

        $pesan = PesanKonsultasi::create([
            'id_konsultasi' => $konsul->id_konsultasi,
            'id_pengirim' => $request->user()->id,
            'peran' => 'pasien',
            'isi_pesan' => trim($data['isi_pesan']),
        ]);

        return response()->json(['status' => true, 'data' => $pesan], 201);
    }
}