<?php

use App\Http\Controllers\Admin\DokterController;
use App\Http\Controllers\Admin\JadwalController;
use App\Http\Controllers\Admin\PoliController;
use App\Http\Controllers\Admin\PortalController;
use App\Http\Controllers\Auth\WebAuthController;
use App\Http\Controllers\Dokter\PortalDokterController;
use Illuminate\Support\Facades\Route;

// BARU: login web (deteksi role otomatis)
Route::get('/', [WebAuthController::class, 'home']);
Route::get('/login', [WebAuthController::class, 'showLogin'])->name('login');
Route::post('/login', [WebAuthController::class, 'login'])->name('login.submit');
Route::post('/logout', [WebAuthController::class, 'logout'])->name('logout');

Route::prefix('admin')->name('admin.')->middleware(['auth'])->group(function () {
    Route::post('/puskesmas', [PortalController::class, 'switchPuskesmas'])->name('puskesmas.switch');
    Route::get('/dashboard', [PortalController::class, 'dashboard'])->name('dashboard');
    Route::patch('/antrean/{id}/status', [PortalController::class, 'updateStatusAntrean'])->name('antrean.status');
    Route::get('/knowledge', [PortalController::class, 'knowledge'])->name('knowledge');
    Route::post('/knowledge', [PortalController::class, 'storeKnowledge'])->name('knowledge.store');
    Route::put('/knowledge/{id}', [PortalController::class, 'updateKnowledge'])->name('knowledge.update');
    Route::delete('/knowledge/{id}', [PortalController::class, 'destroyKnowledge'])->name('knowledge.destroy');
    Route::get('/chat-logs', [PortalController::class, 'chatLogs'])->name('chat_logs');
    Route::get('/pasien', [PortalController::class, 'pasien'])->name('pasien');
    Route::get('/konsultasi', [PortalController::class, 'konsultasi'])->name('konsultasi');
    Route::patch('/konsultasi/{id}/balas', [PortalController::class, 'balasKonsultasi'])->name('konsultasi.balas');

    // ===== BARU: Kelola Poli / Dokter / Jadwal =====
    Route::get('/poli', [PoliController::class, 'index'])->name('poli');
    Route::post('/poli', [PoliController::class, 'store'])->name('poli.store');
    Route::put('/poli/{id}', [PoliController::class, 'update'])->name('poli.update');
    Route::delete('/poli/{id}', [PoliController::class, 'destroy'])->name('poli.destroy');

    Route::get('/dokter', [DokterController::class, 'index'])->name('dokter');
    Route::post('/dokter', [DokterController::class, 'store'])->name('dokter.store');
    Route::put('/dokter/{id}', [DokterController::class, 'update'])->name('dokter.update');
    Route::delete('/dokter/{id}', [DokterController::class, 'destroy'])->name('dokter.destroy');

    Route::get('/jadwal', [JadwalController::class, 'index'])->name('jadwal');
    Route::post('/jadwal', [JadwalController::class, 'store'])->name('jadwal.store');
    Route::put('/jadwal/{id}', [JadwalController::class, 'update'])->name('jadwal.update');
    Route::delete('/jadwal/{id}', [JadwalController::class, 'destroy'])->name('jadwal.destroy');
});

// BARU: Portal Dokter (role: nakes)
Route::prefix('dokter')->name('dokter.')->middleware(['auth', 'role:nakes'])->group(function () {
    Route::get('/dashboard', [PortalDokterController::class, 'dashboard'])->name('dashboard');
    Route::get('/riwayat', [PortalDokterController::class, 'riwayat'])->name('riwayat');
    Route::get('/konsultasi/{id}', [PortalDokterController::class, 'show'])->name('show');
    Route::get('/konsultasi/{id}/pesan', [PortalDokterController::class, 'pesan'])->name('pesan');
    Route::post('/konsultasi/{id}/pesan', [PortalDokterController::class, 'kirimPesan'])->name('pesan.kirim');
    Route::post('/konsultasi/{id}/tanggapan', [PortalDokterController::class, 'tanggapan'])->name('tanggapan');
    Route::patch('/konsultasi/{id}/status', [PortalDokterController::class, 'status'])->name('status');
});