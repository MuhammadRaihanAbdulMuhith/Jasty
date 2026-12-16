<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        if (!Schema::hasTable('polis')) {
            Schema::create('polis', function (Blueprint $table) {
                $table->id('id_poli');
                $table->string('nama_poli', 60)->unique();
                $table->string('deskripsi', 200)->nullable();
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('dokters')) {
            Schema::create('dokters', function (Blueprint $table) {
                $table->id('id_dokter');
                $table->foreignId('id_user')->unique()->constrained('users')->cascadeOnDelete();
                $table->foreignId('id_poli')->constrained('polis', 'id_poli');
                $table->string('nama_dokter', 100);
                $table->string('spesialisasi', 100)->nullable();
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('jadwal_praktiks')) {
            Schema::create('jadwal_praktiks', function (Blueprint $table) {
                $table->id('id_jadwal');
                $table->foreignId('id_dokter')->constrained('dokters', 'id_dokter')->cascadeOnDelete();
                $table->string('hari', 10);
                $table->string('jam_mulai', 5);
                $table->string('jam_selesai', 5);
                $table->timestamps();
            });
        }

        // Tabel konsultasis lama hanya DITAMBAH kolom, masing-masing dicek dulu.
        $statusBaruDitambah = !Schema::hasColumn('konsultasis', 'status_konsultasi');

        Schema::table('konsultasis', function (Blueprint $table) use ($statusBaruDitambah) {
            if (!Schema::hasColumn('konsultasis', 'id_dokter')) {
                $table->unsignedBigInteger('id_dokter')->nullable()->index();
            }
            if ($statusBaruDitambah) {
                $table->string('status_konsultasi', 20)->default('Menunggu'); // Menunggu | Diproses | Selesai
            }
            if (!Schema::hasColumn('konsultasis', 'kategori_keluhan')) {
                $table->string('kategori_keluhan', 60)->nullable();
            }
            if (!Schema::hasColumn('konsultasis', 'skor_kategori')) {
                $table->float('skor_kategori')->nullable();
            }
        });

        // Konsultasi lama (yang dijawab otomatis) ditandai Selesai.
        // Hanya dijalankan SEKALI, yaitu saat kolom status_konsultasi baru dibuat.
        if ($statusBaruDitambah) {
            DB::table('konsultasis')->update(['status_konsultasi' => 'Selesai']);
        }

        if (!Schema::hasTable('pesan_konsultasis')) {
            Schema::create('pesan_konsultasis', function (Blueprint $table) {
                $table->id('id_pesan');
                $table->foreignId('id_konsultasi')->constrained('konsultasis', 'id_konsultasi')->cascadeOnDelete();
                $table->foreignId('id_pengirim')->constrained('users')->cascadeOnDelete();
                $table->string('peran_pengirim', 10); // pasien | nakes
                $table->text('isi');
                $table->boolean('dibaca')->default(false);
                $table->timestamps();
                $table->index(['id_konsultasi', 'id_pesan']);
            });
        }

        if (!Schema::hasTable('notifikasis')) {
            Schema::create('notifikasis', function (Blueprint $table) {
                $table->id('id_notifikasi');
                $table->foreignId('id_user')->constrained('users')->cascadeOnDelete();
                $table->unsignedBigInteger('id_konsultasi')->nullable();
                $table->string('judul', 100);
                $table->string('isi', 255);
                $table->boolean('dibaca')->default(false);
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('notifikasis');
        Schema::dropIfExists('pesan_konsultasis');

        foreach (['skor_kategori', 'kategori_keluhan', 'status_konsultasi'] as $kolom) {
            if (Schema::hasColumn('konsultasis', $kolom)) {
                Schema::table('konsultasis', fn (Blueprint $t) => $t->dropColumn($kolom));
            }
        }
        if (Schema::hasColumn('konsultasis', 'id_dokter')) {
            Schema::table('konsultasis', function (Blueprint $t) {
                $t->dropIndex(['id_dokter']);
                $t->dropColumn('id_dokter');
            });
        }

        Schema::dropIfExists('jadwal_praktiks');
        Schema::dropIfExists('dokters');
        Schema::dropIfExists('polis');
    }
};