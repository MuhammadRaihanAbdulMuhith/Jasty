<?php

use App\Http\Controllers\Api\JastyApiController;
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
    Route::get('/konsultasi', [JastyApiController::class, 'getKonsultasi']);
    Route::post('/konsultasi', [JastyApiController::class, 'storeKonsultasi']);
});