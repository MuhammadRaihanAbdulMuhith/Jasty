<?php

namespace Database\Seeders;

use App\Models\Dokter;
use App\Models\Poli;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class KonsultasiSeeder extends Seeder
{
    public function run(): void
    {
        $akun = [
            ['email' => 'pasien@jasty.test',  'name' => 'Pasien Uji',        'nik' => '3201000000000001', 'no_telepon' => '081200000001', 'role' => 'pasien'],
            ['email' => 'dokter@jasty.test',  'name' => 'dr. Rina Marlina',  'nik' => '3201000000000002', 'no_telepon' => '081200000002', 'role' => 'nakes'],
            ['email' => 'petugas@jasty.test', 'name' => 'Petugas Puskesmas', 'nik' => '3201000000000003', 'no_telepon' => '081200000003', 'role' => 'petugas'],
        ];

        $users = [];
        foreach ($akun as $a) {
            $users[$a['role']] = User::updateOrCreate(
                ['email' => $a['email']],
                $a + ['password' => Hash::make('Jasty123!')]
            );
        }

        $poli = [];
        foreach (['Poli Umum' => 'Pemeriksaan kesehatan umum', 'Poli Gigi' => 'Kesehatan gigi dan mulut', 'Poli KIA' => 'Kesehatan ibu dan anak'] as $nama => $desk) {
            $poli[$nama] = Poli::firstOrCreate(['nama_poli' => $nama], ['deskripsi' => $desk]);
        }

        $dokter = Dokter::updateOrCreate(
            ['id_user' => $users['nakes']->id],
            ['id_poli' => $poli['Poli Umum']->id_poli, 'nama_dokter' => 'dr. Rina Marlina', 'spesialisasi' => 'Dokter Umum']
        );

        if ($dokter->jadwals()->count() === 0) {
            foreach (['Senin', 'Rabu', 'Jumat'] as $hari) {
                $dokter->jadwals()->create(['hari' => $hari, 'jam_mulai' => '08:00', 'jam_selesai' => '12:00']);
            }
        }
    }
}