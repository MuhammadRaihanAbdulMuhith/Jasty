<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::table('konsultasis', function (Blueprint $table) {
            $table->string('kategori_keluhan', 100)->nullable()->after('keluhan');
            $table->timestamp('waktu_klasifikasi')->nullable()->after('kategori_keluhan');
            $table->timestamp('waktu_selesai')->nullable()->after('status');
        });

        // Perluas status; nilai lama 'Dijawab' tetap dipertahankan agar data lama aman.
        if (DB::getDriverName() === 'mysql') {
            DB::statement("ALTER TABLE konsultasis MODIFY status ENUM('Menunggu','Dijawab','Berlangsung','Selesai') NOT NULL DEFAULT 'Menunggu'");
        }

        Schema::create('pesan_konsultasis', function (Blueprint $table) {
            $table->id('id_pesan');
            $table->foreignId('id_konsultasi')->constrained('konsultasis', 'id_konsultasi')->cascadeOnDelete();
            $table->foreignId('id_pengirim')->constrained('users')->cascadeOnDelete();
            $table->enum('peran', ['pasien', 'nakes']);
            $table->text('isi_pesan');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pesan_konsultasis');

        if (DB::getDriverName() === 'mysql') {
            DB::table('konsultasis')->whereIn('status', ['Berlangsung', 'Selesai'])->update(['status' => 'Dijawab']);
            DB::statement("ALTER TABLE konsultasis MODIFY status ENUM('Menunggu','Dijawab') NOT NULL DEFAULT 'Dijawab'");
        }

        Schema::table('konsultasis', function (Blueprint $table) {
            $table->dropColumn(['kategori_keluhan', 'waktu_klasifikasi', 'waktu_selesai']);
        });
    }
};