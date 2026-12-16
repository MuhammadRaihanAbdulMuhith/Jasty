<?php

namespace Database\Seeders;

use App\Models\Antrean;
use App\Models\ChatLog;
use App\Models\Intent;
use App\Models\KnowledgeResponse;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::create([
            'name' => 'Petugas Loket',
            'nik' => '1571010101900001',
            'email' => 'admin@jasty.go.id',
            'no_telepon' => '081274001122',
            'password' => Hash::make('password123'),
            'role' => 'petugas',
        ]);

        $budi = User::create([
            'name' => 'Budi Santoso',
            'nik' => '1501440203920001',
            'email' => 'budi@gmail.com',
            'no_telepon' => '082188990001',
            'password' => Hash::make('password123'),
            'role' => 'pasien',
        ]);

        $siti = User::create([
            'name' => 'Siti Aminah',
            'nik' => '1501445506950002',
            'email' => 'siti@gmail.com',
            'no_telepon' => '082188990002',
            'password' => Hash::make('password123'),
            'role' => 'pasien',
        ]);

        $dataKB = [
            [
                'kode' => 'INT-001',
                'nama' => 'Jadwal Pelayanan Poli',
                'desc' => 'Senin–Sabtu sesuai jadwal poli',
                'keywords' => 'jadwal,jam,buka,tutup,hari,senin,sabtu,pelayanan,operasional',
                'jawaban' => "Jadwal Pelayanan Poli Puskesmas Putri Ayu:\n• Senin – Kamis: 07.30 – 14.00 WIB\n• Jumat: 07.30 – 11.30 WIB\n• Sabtu: 07.30 – 13.00 WIB\nLoket pendaftaran tutup 30 menit sebelum jam pelayanan berakhir."
            ],
            [
                'kode' => 'INT-002',
                'nama' => 'Syarat Pendaftaran BPJS',
                'desc' => 'Dokumen untuk kunjungan Anda',
                'keywords' => 'syarat bpjs,daftar bpjs,berkas bpjs,dokumen bpjs,syarat pendaftaran,kartu bpjs,kis,faskes',
                'jawaban' => "Untuk pendaftaran BPJS, siapkan:\n1. KTP atau Kartu Keluarga\n2. Kartu BPJS / KIS yang aktif\n3. Kartu berobat, jika sudah memiliki\n\nPastikan faskes tingkat pertama Anda terdaftar di Puskesmas Putri Ayu, ya."
            ],
            [
                'kode' => 'INT-003',
                'nama' => 'Jenis Poli',
                'desc' => 'Pilihan layanan kesehatan',
                'keywords' => 'poli,layanan,periksa,gigi,umum,kia,ibu,anak,imunisasi,obat,farmasi',
                'jawaban' => "Tersedia layanan poli di Puskesmas Putri Ayu:\n• Poli Umum\n• Poli Gigi & Mulut\n• Poli KIA / KB & Imunisasi\n• Ruang Farmasi & Laboratorium Sederhana\nSilakan pilih layanan sesuai kebutuhan kesehatan Anda."
            ],
            [
                'kode' => 'INT-004',
                'nama' => 'Alur Rujukan',
                'desc' => 'Panduan rujukan tahap demi tahap',
                'keywords' => 'rujukan,rujuk,rs,rumah sakit,spesialis,surat',
                'jawaban' => "Alur Rujukan Pasien BPJS:\n1. Daftar dan lakukan pemeriksaan awal oleh dokter di Puskesmas Putri Ayu.\n2. Rujukan ke Rumah Sakit hanya diberikan berdasarkan indikasi medis dokter.\n3. Petugas menerbitkan surat rujukan digital P-Care BPJS."
            ],
            [
                'kode' => 'INT-005',
                'nama' => 'Antrean Online',
                'desc' => 'Cara mengambil nomor antrean dari HP',
                'keywords' => 'antrean,antri,nomor,daftar online,booking',
                'jawaban' => "Masuk ke menu Antrean Online pada aplikasi JASTY, pilih Poli dan tanggal kunjungan, lalu simpan nomor antrean yang Anda terima untuk dikonfirmasi petugas di loket."
            ],
            [
                'kode' => 'INT-006',
                'nama' => 'Konsultasi Dokter',
                'desc' => 'Tanya jawab keluhan awal',
                'keywords' => 'konsultasi,dokter,sakit,keluhan,demam,batuk',
                'jawaban' => "Buka menu Konsultasi Dokter pada halaman Beranda JASTY untuk mengirimkan keluhan awal Anda kepada tenaga kesehatan Puskesmas Putri Ayu."
            ],
        ];

        foreach ($dataKB as $item) {
            $intent = Intent::create([
                'kode_intent' => $item['kode'],
                'nama_layanan' => $item['nama'],
                'deskripsi_singkat' => $item['desc'],
                'keywords' => $item['keywords'],
            ]);

            KnowledgeResponse::create([
                'id_intent' => $intent->id_intent,
                'id_admin' => $admin->id,
                'teks_jawaban' => $item['jawaban'],
                'tanggal_verifikasi' => now()->toDateString(),
            ]);
        }

        Antrean::create([
            'id_user' => $budi->id,
            'nomor_antrean' => 'A-014',
            'puskesmas' => 'Puskesmas Putri Ayu',
            'poli' => 'Umum',
            'penjamin' => 'BPJS Kesehatan',
            'tanggal_kunjungan' => now()->toDateString(),
            'jam_estimasi' => '09.45',
            'status_kehadiran' => 'Belum hadir',
        ]);

        Antrean::create([
            'id_user' => $siti->id,
            'nomor_antrean' => 'A-015',
            'puskesmas' => 'Puskesmas Putri Ayu',
            'poli' => 'Umum',
            'penjamin' => 'BPJS Kesehatan',
            'tanggal_kunjungan' => now()->toDateString(),
            'jam_estimasi' => '09.50',
            'status_kehadiran' => 'Hadir',
        ]);

        ChatLog::create([
            'id_user' => $budi->id,
            'pesan_pengguna' => 'Apa saja syarat pendaftaran pasien BPJS?',
            'balasan_bot' => "Untuk pendaftaran BPJS, siapkan:\n1. KTP atau Kartu Keluarga\n2. Kartu BPJS / KIS yang aktif\n3. Kartu berobat, jika sudah memiliki",
            'intent_terdeteksi' => 'INT-002',
            'confidence_score' => 0.92,
            'status_respon' => 'SUCCESS',
        ]);

        ChatLog::create([
            'id_user' => $budi->id,
            'pesan_pengguna' => 'Bisa bantu cek status BPJS saya?',
            'balasan_bot' => 'Maaf, saya belum bisa mengecek status kepesertaan. Petugas kami siap membantu.',
            'intent_terdeteksi' => 'FALLBACK',
            'confidence_score' => 0.35,
            'status_respon' => 'FALLBACK',
        ]);
            $this->call(KonsultasiSeeder::class);
    }
}