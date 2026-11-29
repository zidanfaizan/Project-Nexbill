<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class HealthController extends Controller
{
    /**
     * Endpoint healthcheck publik untuk verifikasi kesiapan API dan koneksi database.
     */
    public function __invoke(): JsonResponse
    {
        try {
            DB::select('SELECT 1');
            $dbStatus = 'connected';
        } catch (\Throwable) {
            return response()->json([
                'success' => false,
                'status' => 'degraded',
                'database' => 'disconnected',
            ], 503);
        }

        return response()->json([
            'success' => true,
            'status' => 'ok',
            'app' => config('app.name'),
            'environment' => config('app.env'),
            'database' => $dbStatus,
            'timestamp' => now()->toISOString(),
        ], 200);
    }
}
