<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        // 1. Tambah kolom nik, no_telepon, role pada tabel users bawaan
        Schema::table('users', function (Blueprint $table) {
            $table->string('nik', 16)->nullable()->unique()->after('name');
            $table->string('no_telepon', 15)->nullable()->after('email');
            $table->enum('role', ['pasien', 'petugas', 'nakes'])->default('pasien')->after('password');
        });

        // 2. Tabel Intents
        Schema::create('intents', function (Blueprint $table) {
            $table->id('id_intent');
            $table->string('kode_intent', 20)->unique();
            $table->string('nama_layanan', 100);
            $table->string('deskripsi_singkat', 150)->nullable();
            $table->string('keywords'); // kata kunci pemisah koma untuk pencocokan non-ML
            $table->timestamps();
        });

        // 3. Tabel Knowledge Responses
        Schema::create('knowledge_responses', function (Blueprint $table) {
            $table->id('id_response');
            $table->foreignId('id_intent')->constrained('intents', 'id_intent')->cascadeOnDelete();
            $table->foreignId('id_admin')->nullable()->constrained('users')->nullOnDelete();
            $table->text('teks_jawaban');
            $table->date('tanggal_verifikasi');
            $table->timestamps();
        });

        // 4. Tabel Chat Logs
        Schema::create('chat_logs', function (Blueprint $table) {
            $table->id('id_log');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
            $table->text('pesan_pengguna');
            $table->text('balasan_bot');
            $table->string('intent_terdeteksi', 50)->default('UNKNOWN');
            $table->float('confidence_score')->default(0);
            $table->enum('status_respon', ['SUCCESS', 'FALLBACK'])->default('SUCCESS');
            $table->timestamps();
        });

        // 5. Tabel Antrean Online (Agar sinkron dengan kartu Beranda Flutter & Dashboard Web)
        Schema::create('antreans', function (Blueprint $table) {
            $table->id('id_antrean');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
            $table->string('nomor_antrean', 15);
            $table->string('puskesmas')->default('Puskesmas Putri Ayu');
            $table->enum('poli', ['Umum', 'Gigi', 'KIA', 'Imunisasi']);
            $table->string('penjamin')->default('BPJS Kesehatan');
            $table->date('tanggal_kunjungan');
            $table->string('jam_estimasi', 10)->default('09.45');
            $table->enum('status_kehadiran', ['Belum hadir', 'Hadir', 'Tidak hadir', 'Selesai'])->default('Belum hadir');
            $table->timestamps();
        });

        // 6. Tabel Konsultasi Dokter (Agar menu Konsultasi Dokter di Flutter berfungsi nyata)
        Schema::create('konsultasis', function (Blueprint $table) {
            $table->id('id_konsultasi');
            $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
            $table->string('poli');
            $table->string('nama_dokter');
            $table->text('keluhan');
            $table->text('tanggapan_dokter')->nullable();
            $table->enum('status', ['Menunggu', 'Dijawab'])->default('Dijawab');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('konsultasis');
        Schema::dropIfExists('antreans');
        Schema::dropIfExists('chat_logs');
        Schema::dropIfExists('knowledge_responses');
        Schema::dropIfExists('intents');
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['nik', 'no_telepon', 'role']);
        });
    }
};