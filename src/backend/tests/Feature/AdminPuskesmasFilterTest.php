<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AdminPuskesmasFilterTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_dashboard_and_pasien_filter_by_selected_puskesmas(): void
    {
        $pasienPutriAyu = User::create([
            'name' => 'Pasien Putri Ayu',
            'nik' => '1571000000000001',
            'email' => 'putriayu@example.com',
            'no_telepon' => '081200000001',
            'password' => bcrypt('password123'),
            'role' => 'pasien',
        ]);

        $pasienPakuanBaru = User::create([
            'name' => 'Pasien Pakuan Baru',
            'nik' => '1571000000000002',
            'email' => 'pakuanbaru@example.com',
            'no_telepon' => '081200000002',
            'password' => bcrypt('password123'),
            'role' => 'pasien',
        ]);

        Sanctum::actingAs($pasienPutriAyu);
        $res1 = $this->postJson('/api/antrean', [
            'puskesmas' => 'Puskesmas Putri Ayu',
            'poli' => 'Umum',
            'penjamin' => 'BPJS Kesehatan',
            'tanggal_kunjungan' => '2026-12-10',
        ]);
        $res1->assertCreated();
        $this->assertSame('A-015', $res1->json('data.nomor_antrean'));

        Sanctum::actingAs($pasienPakuanBaru);
        $res2 = $this->postJson('/api/antrean', [
            'puskesmas' => 'Puskesmas Pakuan Baru',
            'poli' => 'Umum',
            'penjamin' => 'Umum / Mandiri',
            'tanggal_kunjungan' => '2026-12-10',
        ]);
        $res2->assertCreated();
        $this->assertSame('A-015', $res2->json('data.nomor_antrean'));
        $pakuanAntreanId = $res2->json('data.id_antrean');

        // Default admin view is Puskesmas Putri Ayu
        $dashboardPutriAyu = $this->get('/admin/dashboard');
        $dashboardPutriAyu->assertOk();
        $dashboardPutriAyu->assertSee('Puskesmas Putri Ayu');
        $dashboardPutriAyu->assertSee('Puskesmas Pakuan Baru');
        $dashboardPutriAyu->assertSee('Puskesmas Talang Bakung');
        $dashboardPutriAyu->assertSee('Pasien Putri Ayu');
        $dashboardPutriAyu->assertDontSee('Pasien Pakuan Baru');

        $pasienListPutriAyu = $this->get('/admin/pasien');
        $pasienListPutriAyu->assertOk();
        $pasienListPutriAyu->assertSee('Pasien Putri Ayu');
        $pasienListPutriAyu->assertDontSee('Pasien Pakuan Baru');

        // Cannot update Pakuan Baru antrean while Putri Ayu admin is active
        $this->patch("/admin/antrean/{$pakuanAntreanId}/status", [
            'status_kehadiran' => 'Hadir',
        ])->assertNotFound();

        // Switch admin dropdown to Puskesmas Pakuan Baru
        $this->post('/admin/puskesmas', [
            'puskesmas' => 'Puskesmas Pakuan Baru',
        ])->assertRedirect();

        $dashboardPakuan = $this->get('/admin/dashboard');
        $dashboardPakuan->assertOk();
        $dashboardPakuan->assertSee('Pasien Pakuan Baru');
        $dashboardPakuan->assertDontSee('Pasien Putri Ayu');

        $pasienListPakuan = $this->get('/admin/pasien');
        $pasienListPakuan->assertOk();
        $pasienListPakuan->assertSee('Pasien Pakuan Baru');
        $pasienListPakuan->assertDontSee('Pasien Putri Ayu');

        // Updating status succeeds under Pakuan Baru admin
        $this->patch("/admin/antrean/{$pakuanAntreanId}/status", [
            'status_kehadiran' => 'Hadir',
        ])->assertRedirect();
        $this->assertDatabaseHas('antreans', [
            'id_antrean' => $pakuanAntreanId,
            'status_kehadiran' => 'Hadir',
        ]);

        // Switch to Puskesmas Talang Bakung (no antrean yet)
        $this->post('/admin/puskesmas', [
            'puskesmas' => 'Puskesmas Talang Bakung',
        ])->assertRedirect();

        $dashboardTalang = $this->get('/admin/dashboard');
        $dashboardTalang->assertOk();
        $dashboardTalang->assertDontSee('Pasien Putri Ayu');
        $dashboardTalang->assertDontSee('Pasien Pakuan Baru');
        $dashboardTalang->assertSee('Belum ada antrean pasien untuk Puskesmas Talang Bakung.');

        $konsultasiTalang = $this->get('/admin/konsultasi');
        $konsultasiTalang->assertOk();
        $konsultasiTalang->assertSee('Belum ada konsultasi pasien untuk Puskesmas Talang Bakung.');

        $chatLogsTalang = $this->get('/admin/chat-logs');
        $chatLogsTalang->assertOk();
        $chatLogsTalang->assertSee('Belum ada riwayat percakapan pasien untuk Puskesmas Talang Bakung.');
    }

    public function test_admin_dashboard_displays_inputted_nama_pasien_instead_of_account_name(): void
    {
        $akun = User::create([
            'name' => 'Nama Akun Login',
            'nik' => '1571000000000099',
            'email' => 'akun@example.com',
            'no_telepon' => '081200000099',
            'password' => bcrypt('password123'),
            'role' => 'pasien',
        ]);

        Sanctum::actingAs($akun);
        $response = $this->postJson('/api/antrean', [
            'nama_pasien' => 'Nama Pasien Input',
            'puskesmas' => 'Puskesmas Putri Ayu',
            'poli' => 'Umum',
            'penjamin' => 'BPJS Kesehatan',
            'tanggal_kunjungan' => '2026-12-10',
        ]);

        $response->assertCreated();
        $this->assertSame('Nama Pasien Input', $response->json('data.nama_pasien'));

        $dashboard = $this->get('/admin/dashboard');
        $dashboard->assertOk();
        $dashboard->assertSee('Nama Pasien Input');
        $dashboard->assertDontSee('Nama Akun Login');

        $searchDashboard = $this->get('/admin/dashboard?search=Nama+Pasien+Input');
        $searchDashboard->assertOk();
        $searchDashboard->assertSee('Nama Pasien Input');
    }
}
