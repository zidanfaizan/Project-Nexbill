<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\TransactionController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Autentikasi Publik
    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
    });

    // Endpoint Terproteksi Token Sanctum
    Route::middleware('auth:sanctum')->group(function () {
        // Autentikasi User
        Route::prefix('auth')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
        });

        // Manajemen Kategori
        Route::apiResource('categories', CategoryController::class);

        // Manajemen Transaksi
        Route::apiResource('transactions', TransactionController::class);
    });
});
