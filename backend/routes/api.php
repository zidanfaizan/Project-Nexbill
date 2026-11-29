<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\HealthController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\SubscriptionController;
use App\Http\Controllers\Api\TransactionController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Healthcheck Publik (Verifikasi status API & koneksi database)
    Route::get('/health', HealthController::class);

    // Autentikasi Publik (dengan rate limiter anti brute-force)
    Route::prefix('auth')->middleware('throttle:30,1')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
    });

    // Endpoint Terproteksi Token Sanctum
    Route::middleware('auth:sanctum')->group(function () {
        // Autentikasi User
        Route::prefix('auth')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
            Route::put('/profile', [AuthController::class, 'updateProfile']);
        });

        // Dashboard & Analitik Keuangan
        Route::get('/dashboard', [DashboardController::class, 'summary']);
        Route::get('/analytics/expenses', [DashboardController::class, 'expenseTrend']);
        Route::get('/analytics/categories', [DashboardController::class, 'categoryDistribution']);

        // Manajemen Kategori
        Route::apiResource('categories', CategoryController::class);

        // Manajemen Transaksi
        Route::apiResource('transactions', TransactionController::class);

        // Manajemen Langganan Digital & Pembayaran
        Route::post('/subscriptions/{subscription}/pay', [SubscriptionController::class, 'pay']);
        Route::get('/subscriptions/{subscription}/payments', [SubscriptionController::class, 'payments']);
        Route::apiResource('subscriptions', SubscriptionController::class);

        // Notification Center
        Route::get('/notifications', [NotificationController::class, 'index']);
        Route::patch('/notifications/read-all', [NotificationController::class, 'markAllAsRead']);
        Route::patch('/notifications/{notification}/read', [NotificationController::class, 'markAsRead']);
    });
});
