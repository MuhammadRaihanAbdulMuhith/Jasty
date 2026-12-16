<?php

use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\PortalController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;

// Saat web pertama kali dibuka lewat http://127.0.0.1:8000, pastikan mulai dari Login
Route::get('/', function (Request $request) {
    if (Auth::check()) {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
    }
    return redirect()->route('admin.login');
});

Route::get('/admin', fn () => redirect()->route('admin.login'));

// Autentikasi Web Admin
Route::get('/login', [AdminAuthController::class, 'showLoginForm'])->name('login');
Route::get('/admin/login', [AdminAuthController::class, 'showLoginForm'])->name('admin.login');
Route::post('/admin/login', [AdminAuthController::class, 'login'])->name('admin.login.submit');
Route::post('/admin/logout', [AdminAuthController::class, 'logout'])->name('admin.logout');

// Halaman Admin Terproteksi
Route::prefix('admin')->middleware('auth')->group(function () {
    Route::get('/dashboard', [PortalController::class, 'dashboard'])->name('admin.dashboard');
    Route::patch('/antrean/{id}/status', [PortalController::class, 'updateStatusAntrean'])->name('admin.antrean.status');

    Route::get('/knowledge', [PortalController::class, 'knowledge'])->name('admin.knowledge');
    Route::post('/knowledge', [PortalController::class, 'storeKnowledge'])->name('admin.knowledge.store');
    Route::put('/knowledge/{id}', [PortalController::class, 'updateKnowledge'])->name('admin.knowledge.update');
    Route::delete('/knowledge/{id}', [PortalController::class, 'destroyKnowledge'])->name('admin.knowledge.destroy');

    Route::get('/chat-logs', [PortalController::class, 'chatLogs'])->name('admin.chat_logs');
    Route::get('/pasien', [PortalController::class, 'pasien'])->name('admin.pasien');
    Route::get('/konsultasi', [PortalController::class, 'konsultasi'])->name('admin.konsultasi');
    Route::post('/konsultasi/{id}/balas', [PortalController::class, 'balasKonsultasi'])->name('admin.konsultasi.balas');
});