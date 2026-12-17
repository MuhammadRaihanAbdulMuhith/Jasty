<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        if (!Schema::hasTable('pesan_konsultasis')) {
            return;
        }

        $mysql = in_array(DB::getDriverName(), ['mysql', 'mariadb'], true);

        // peran -> peran_pengirim
        if (Schema::hasColumn('pesan_konsultasis', 'peran') && !Schema::hasColumn('pesan_konsultasis', 'peran_pengirim')) {
            if ($mysql) {
                DB::statement('ALTER TABLE `pesan_konsultasis` CHANGE `peran` `peran_pengirim` VARCHAR(10) NOT NULL');
            } else {
                Schema::table('pesan_konsultasis', fn (Blueprint $t) => $t->renameColumn('peran', 'peran_pengirim'));
            }
        }

        // isi_pesan -> isi
        if (Schema::hasColumn('pesan_konsultasis', 'isi_pesan') && !Schema::hasColumn('pesan_konsultasis', 'isi')) {
            if ($mysql) {
                DB::statement('ALTER TABLE `pesan_konsultasis` CHANGE `isi_pesan` `isi` TEXT NOT NULL');
            } else {
                Schema::table('pesan_konsultasis', fn (Blueprint $t) => $t->renameColumn('isi_pesan', 'isi'));
            }
        }

        // kolom dibaca
        if (!Schema::hasColumn('pesan_konsultasis', 'dibaca')) {
            Schema::table('pesan_konsultasis', function (Blueprint $t) {
                $t->boolean('dibaca')->default(false);
            });
        }
    }

    public function down(): void
    {
        // Sengaja dikosongkan.
    }
};                    