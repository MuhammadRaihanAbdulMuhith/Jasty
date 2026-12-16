<?php

use App\Http\Controllers\Api\JastyApiController;
use App\Http\Controllers\Api\KonsultasiApiController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [JastyApiController::class, 'register']);
Route::post('/login', [JastyApiController::class, 'login']);
Route::get('/knowledge', [JastyApiController::class, 'getKnowledge']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [JastyApiController::class, 'logout']);
    Route::post('/chat/ask', [JastyApiController::class, 'askChatbot']);
    Route::get('/chat/history', [JastyApiController::class, 'getChatHistory']);
    Route::get('/antrean', [JastyApiController::class, 'getAntrean']);
    Route::post('/antrean', [JastyApiController::class, 'storeAntrean']);
    Route::patch('/antrean/{id}/cancel', [JastyApiController::class, 'cancelAntrean']);

    // === Konsultasi Online (DIUBAH: dua baris lama diarahkan ke controller baru) ===
    Route::get('/konsultasi', [KonsultasiApiController::class, 'index']);
    Route::post('/konsultasi', [KonsultasiApiController::class, 'store']);

    // === Konsultasi Online (BARU) ===
    Route::get('/poli', [KonsultasiApiController::class, 'poli']);
    Route::get('/dokter', [KonsultasiApiController::class, 'dokter']);
    Route::get('/konsultasi/{id}', [KonsultasiApiController::class, 'show']);
    Route::get('/konsultasi/{id}/pesan', [KonsultasiApiController::class, 'pesan']);
    Route::post('/konsultasi/{id}/pesan', [KonsultasiApiController::class, 'kirimPesan']);
    Route::get('/notifikasi', [KonsultasiApiController::class, 'notifikasi']);
    Route::post('/notifikasi/baca-semua', [KonsultasiApiController::class, 'bacaSemuaNotifikasi']);
    Route::post('/notifikasi/{id}/baca', [KonsultasiApiController::class, 'bacaNotifikasi']);
});