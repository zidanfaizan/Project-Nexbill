<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\DashboardService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __construct(
        protected DashboardService $dashboardService
    ) {}

    /**
     * Mengambil ringkasan ringkas status finansial dan langganan pengguna.
     */
    public function summary(Request $request): JsonResponse
    {
        $month = $request->query('month') ? (int) $request->query('month') : null;
        $year = $request->query('year') ? (int) $request->query('year') : null;

        $summary = $this->dashboardService->getSummary($request->user(), $month, $year);

        return response()->json([
            'success' => true,
            'data' => $summary,
        ], 200);
    }

    /**
     * Mengambil tren pengeluaran dan pemasukan selama 6 bulan terakhir.
     */
    public function expenseTrend(Request $request): JsonResponse
    {
        $months = $request->query('months', 6);
        $trend = $this->dashboardService->getExpenseTrend($request->user(), (int) $months);

        return response()->json([
            'success' => true,
            'data' => $trend,
        ], 200);
    }

    /**
     * Mengambil distribusi pengeluaran berdasarkan kategori untuk grafik pie/bar.
     */
    public function categoryDistribution(Request $request): JsonResponse
    {
        $month = $request->query('month') ? (int) $request->query('month') : null;
        $year = $request->query('year') ? (int) $request->query('year') : null;

        $distribution = $this->dashboardService->getCategoryDistribution($request->user(), $month, $year);

        return response()->json([
            'success' => true,
            'data' => $distribution,
        ], 200);
    }
}
