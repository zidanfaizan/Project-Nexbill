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
        $validated = $request->validate([
            'month' => ['nullable', 'integer', 'min:1', 'max:12'],
            'year' => ['nullable', 'integer', 'min:2000', 'max:2100'],
        ]);

        $month = isset($validated['month']) ? (int) $validated['month'] : null;
        $year = isset($validated['year']) ? (int) $validated['year'] : null;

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
        $validated = $request->validate([
            'months' => ['nullable', 'integer', 'min:1', 'max:24'],
            'month' => ['nullable', 'integer', 'min:1', 'max:12'],
            'year' => ['nullable', 'integer', 'min:2000', 'max:2100'],
        ]);

        $months = isset($validated['months']) ? (int) $validated['months'] : 6;
        $month = isset($validated['month']) ? (int) $validated['month'] : null;
        $year = isset($validated['year']) ? (int) $validated['year'] : null;

        $trend = $this->dashboardService->getExpenseTrend($request->user(), $months, $month, $year);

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
        $validated = $request->validate([
            'month' => ['nullable', 'integer', 'min:1', 'max:12'],
            'year' => ['nullable', 'integer', 'min:2000', 'max:2100'],
        ]);

        $month = isset($validated['month']) ? (int) $validated['month'] : null;
        $year = isset($validated['year']) ? (int) $validated['year'] : null;

        $distribution = $this->dashboardService->getCategoryDistribution($request->user(), $month, $year);

        return response()->json([
            'success' => true,
            'data' => $distribution,
        ], 200);
    }
}
