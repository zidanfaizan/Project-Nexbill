<?php

namespace App\Services;

use App\Http\Resources\SubscriptionResource;
use App\Http\Resources\TransactionResource;
use App\Models\Category;
use App\Models\Subscription;
use App\Models\Transaction;
use App\Models\User;
use Carbon\Carbon;

class DashboardService
{
    public function __construct(
        protected SubscriptionService $subscriptionService
    ) {}

    /**
     * Menghasilkan ringkasan komprehensif dasbor keuangan pengguna.
     */
    public function getSummary(User $user, ?int $month = null, ?int $year = null): array
    {
        $targetMonth = $month ?: (int) now()->format('m');
        $targetYear = $year ?: (int) now()->format('Y');

        $startDate = Carbon::createFromDate($targetYear, $targetMonth, 1)->startOfMonth()->format('Y-m-d');
        $endDate = Carbon::createFromDate($targetYear, $targetMonth, 1)->endOfMonth()->format('Y-m-d');

        // Arus Kas Riil (Hanya dari transaksi aktual tercatat di database)
        $incomeSum = (float) Transaction::where('user_id', $user->id)
            ->where('type', 'income')
            ->whereBetween('transaction_date', [$startDate, $endDate])
            ->sum('amount');

        $expenseSum = (float) Transaction::where('user_id', $user->id)
            ->where('type', 'expense')
            ->whereBetween('transaction_date', [$startDate, $endDate])
            ->sum('amount');

        $netBalance = $incomeSum - $expenseSum;

        // Komitmen Langganan Digital Aktif (Dipisahkan agar zero double counting)
        $activeSubscriptions = Subscription::with('category')
            ->where('user_id', $user->id)
            ->where('status', 'active')
            ->get();

        $estimatedMonthlySubscriptionCost = 0.0;
        foreach ($activeSubscriptions as $sub) {
            $estimatedMonthlySubscriptionCost += $this->subscriptionService->calculateNormalizedMonthlyCost(
                (float) $sub->cost,
                $sub->billing_cycle
            );
        }

        // Langganan yang akan segera jatuh tempo (diurutkan tanggal terdekat)
        $upcomingSubscriptions = Subscription::with('category')
            ->where('user_id', $user->id)
            ->where('status', 'active')
            ->whereNotNull('next_billing_date')
            ->orderBy('next_billing_date', 'asc')
            ->take(5)
            ->get();

        // Riwayat 5 transaksi terkini
        $recentTransactions = Transaction::with('category')
            ->where('user_id', $user->id)
            ->orderBy('transaction_date', 'desc')
            ->orderBy('id', 'desc')
            ->take(5)
            ->get();

        return [
            'period' => [
                'month' => $targetMonth,
                'year' => $targetYear,
            ],
            'total_income' => round($incomeSum, 2),
            'total_expense' => round($expenseSum, 2),
            'net_balance' => round($netBalance, 2),
            'active_subscriptions_count' => $activeSubscriptions->count(),
            'estimated_monthly_subscription_cost' => round($estimatedMonthlySubscriptionCost, 2),
            'upcoming_subscriptions' => SubscriptionResource::collection($upcomingSubscriptions),
            'recent_transactions' => TransactionResource::collection($recentTransactions),
        ];
    }

    /**
     * Menghasilkan data tren pengeluaran dan pemasukan selama N bulan terakhir hingga bulan target.
     */
    public function getExpenseTrend(User $user, int $months = 6, ?int $month = null, ?int $year = null): array
    {
        $trend = [];
        $targetMonth = $month ?: (int) now()->format('m');
        $targetYear = $year ?: (int) now()->format('Y');
        $anchorMonth = Carbon::createFromDate($targetYear, $targetMonth, 1)->startOfMonth();

        for ($i = $months - 1; $i >= 0; $i--) {
            $monthDate = $anchorMonth->copy()->subMonths($i);
            $startDate = $monthDate->copy()->startOfMonth()->format('Y-m-d');
            $endDate = $monthDate->copy()->endOfMonth()->format('Y-m-d');

            $income = (float) Transaction::where('user_id', $user->id)
                ->where('type', 'income')
                ->whereBetween('transaction_date', [$startDate, $endDate])
                ->sum('amount');

            $expense = (float) Transaction::where('user_id', $user->id)
                ->where('type', 'expense')
                ->whereBetween('transaction_date', [$startDate, $endDate])
                ->sum('amount');

            $trend[] = [
                'month' => $monthDate->format('Y-m'),
                'label' => $monthDate->locale('id')->isoFormat('MMM'),
                'income' => round($income, 2),
                'expense' => round($expense, 2),
            ];
        }

        return $trend;
    }

    /**
     * Menghasilkan distribusi pengeluaran berdasarkan kategori untuk bulan tertentu.
     */
    public function getCategoryDistribution(User $user, ?int $month = null, ?int $year = null): array
    {
        $targetMonth = $month ?: (int) now()->format('m');
        $targetYear = $year ?: (int) now()->format('Y');

        $startDate = Carbon::createFromDate($targetYear, $targetMonth, 1)->startOfMonth()->format('Y-m-d');
        $endDate = Carbon::createFromDate($targetYear, $targetMonth, 1)->endOfMonth()->format('Y-m-d');

        $totalExpense = (float) Transaction::where('user_id', $user->id)
            ->where('type', 'expense')
            ->whereBetween('transaction_date', [$startDate, $endDate])
            ->sum('amount');

        $categoryExpenses = Transaction::where('transactions.user_id', $user->id)
            ->where('transactions.type', 'expense')
            ->whereBetween('transaction_date', [$startDate, $endDate])
            ->join('categories', 'transactions.category_id', '=', 'categories.id')
            ->selectRaw('categories.id as category_id, categories.name, categories.color, SUM(transactions.amount) as total')
            ->groupBy('categories.id', 'categories.name', 'categories.color')
            ->orderByDesc('total')
            ->get();

        $distribution = [];
        foreach ($categoryExpenses as $item) {
            $catTotal = (float) $item->total;
            $percentage = $totalExpense > 0 ? round(($catTotal / $totalExpense) * 100, 2) : 0;

            $distribution[] = [
                'category_id' => $item->category_id,
                'name' => $item->name,
                'color' => $item->color ?? '#2563EB',
                'total' => round($catTotal, 2),
                'percentage' => $percentage,
            ];
        }

        return $distribution;
    }
}
