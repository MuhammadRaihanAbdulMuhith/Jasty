<?php

use App\Http\Controllers\Admin\PortalController;
use Illuminate\Support\Facades\Route;

Route::get('/', fn() => redirect()->route('admin.dashboard'));

Route::prefix('admin')->name('admin.')->group(function () {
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
});