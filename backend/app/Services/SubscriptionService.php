<?php

namespace App\Services;

use App\Models\Reminder;
use App\Models\Subscription;
use App\Models\Transaction;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class SubscriptionService
{
    /**
     * Menghitung normalisasi biaya langganan ke estimasi bulanan.
     */
    public function calculateNormalizedMonthlyCost(float $cost, string $billingCycle): float
    {
        return match ($billingCycle) {
            'weekly' => round($cost * 52 / 12, 2),
            'quarterly' => round($cost / 3, 2),
            'yearly' => round($cost / 12, 2),
            default => round($cost, 2), // monthly
        };
    }

    /**
     * Menghitung tanggal jatuh tempo berikutnya dengan aman terhadap akhir bulan dan tahun kabisat.
     */
    public function calculateNextBillingDate(Carbon|string $currentDate, string $billingCycle): Carbon
    {
        $date = Carbon::parse($currentDate)->startOfDay();

        return match ($billingCycle) {
            'weekly' => $date->addWeek(),
            'quarterly' => $date->addMonthsNoOverflow(3),
            'yearly' => $date->addYearsNoOverflow(1),
            default => $date->addMonthNoOverflow(), // monthly
        };
    }

    /**
     * Mengambil daftar langganan milik pengguna dengan filter.
     */
    public function getSubscriptions(User $user, array $filters = []): Collection
    {
        $query = Subscription::with('category')
            ->where('user_id', $user->id);

        if (! empty($filters['status'])) {
            $query->where('status', $filters['status']);
        }

        if (! empty($filters['category_id'])) {
            $query->where('category_id', $filters['category_id']);
        }

        return $query->orderBy('next_billing_date', 'asc')->get();
    }

    /**
     * Membuat data langganan digital baru beserta jadwal pengingat awal.
     */
    public function createSubscription(User $user, array $data): Subscription
    {
        return DB::transaction(function () use ($user, $data) {
            $startDate = Carbon::parse($data['start_date'])->startOfDay();
            $nextBillingDate = ! empty($data['next_billing_date'])
                ? Carbon::parse($data['next_billing_date'])->startOfDay()
                : $startDate->copy();

            $subscription = Subscription::create([
                'user_id' => $user->id,
                'category_id' => $data['category_id'],
                'name' => $data['name'],
                'cost' => $data['cost'],
                'billing_cycle' => $data['billing_cycle'],
                'start_date' => $startDate->format('Y-m-d'),
                'next_billing_date' => $nextBillingDate->format('Y-m-d'),
                'reminder_days_before' => $data['reminder_days_before'] ?? 3,
                'auto_renew' => $data['auto_renew'] ?? true,
                'status' => $data['status'] ?? 'active',
                'notes' => $data['notes'] ?? null,
            ]);

            // Jadwalkan reminder awal
            $this->syncReminder($subscription);

            return $subscription->load('category');
        });
    }

    /**
     * Memperbarui informasi langganan dan menjadwalkan ulang reminder.
     */
    public function updateSubscription(Subscription $subscription, array $data): Subscription
    {
        return DB::transaction(function () use ($subscription, $data) {
            $subscription->update($data);

            if (isset($data['next_billing_date']) || isset($data['reminder_days_before']) || isset($data['status'])) {
                $this->syncReminder($subscription);
            }

            return $subscription->load('category');
        });
    }

    /**
     * Menghapus langganan (soft delete) dan membatalkan jadwal reminder.
     */
    public function deleteSubscription(Subscription $subscription): void
    {
        DB::transaction(function () use ($subscription) {
            $subscription->reminders()->where('status', 'scheduled')->delete();
            $subscription->delete();
        });
    }

    /**
     * Eksekusi "Tandai Sudah Dibayar" secara atomik dengan proteksi idempotency.
     */
    public function paySubscription(User $user, Subscription $subscription, array $paymentData = []): array
    {
        $dueDateStr = Carbon::parse($subscription->next_billing_date)->format('Y-m-d');

        // Pengecekan Idempotency aplikasi: apakah siklus ini sudah pernah dibayar?
        $existingTx = Transaction::where('subscription_id', $subscription->id)
            ->whereDate('subscription_due_date', $dueDateStr)
            ->first();

        if ($existingTx) {
            throw ValidationException::withMessages([
                'payment' => ["Pembayaran langganan {$subscription->name} untuk siklus jatuh tempo {$dueDateStr} sudah pernah dicatat."],
            ]);
        }

        return DB::transaction(function () use ($user, $subscription, $dueDateStr, $paymentData) {
            try {
                // 1. Buat catatan transaksi pengeluaran riil
                $paymentDate = $paymentData['payment_date'] ?? now()->format('Y-m-d');
                $paymentMethod = $paymentData['payment_method'] ?? 'Transfer';
                $notes = $paymentData['notes'] ?? "Pembayaran siklus tagihan {$dueDateStr}";

                $transaction = Transaction::create([
                    'user_id' => $user->id,
                    'category_id' => $subscription->category_id,
                    'subscription_id' => $subscription->id,
                    'amount' => $subscription->cost,
                    'type' => 'expense',
                    'description' => "Pembayaran: {$subscription->name}",
                    'transaction_date' => $paymentDate,
                    'subscription_due_date' => $dueDateStr,
                    'payment_method' => $paymentMethod,
                    'notes' => $notes,
                ]);

                // 2. Majukan next_billing_date ke periode berikutnya secara aman
                $nextDueDate = $this->calculateNextBillingDate($subscription->next_billing_date, $subscription->billing_cycle);
                $subscription->next_billing_date = $nextDueDate->format('Y-m-d');
                $subscription->save();

                // 3. Sinkronkan jadwal reminder berikutnya
                $this->syncReminder($subscription);

                return [
                    'transaction' => $transaction->load('category'),
                    'subscription' => $subscription->load('category'),
                ];
            } catch (\Illuminate\Database\QueryException $e) {
                // Tangkap jika terjadi race condition / constraint unik level database (SQLite & MySQL)
                if (
                    $e->getCode() == 23000
                    || str_contains($e->getMessage(), 'UNIQUE constraint failed')
                    || str_contains($e->getMessage(), 'Duplicate entry')
                ) {
                    throw ValidationException::withMessages([
                        'payment' => ["Pembayaran langganan {$subscription->name} untuk siklus jatuh tempo {$dueDateStr} sudah pernah dicatat."],
                    ]);
                }
                throw $e;
            }
        });
    }

    /**
     * Menyinkronkan jadwal reminder berdasarkan status dan tanggal jatuh tempo.
     */
    protected function syncReminder(Subscription $subscription): void
    {
        // Hapus reminder scheduled yang belum terkirim
        $subscription->reminders()->where('status', 'scheduled')->delete();

        if ($subscription->status !== 'active' || ! $subscription->next_billing_date) {
            return;
        }

        $daysBefore = $subscription->reminder_days_before ?? 3;
        $remindAt = Carbon::parse($subscription->next_billing_date)
            ->subDays($daysBefore)
            ->setTime(9, 0, 0);

        Reminder::create([
            'subscription_id' => $subscription->id,
            'remind_at' => $remindAt,
            'status' => 'scheduled',
        ]);
    }
}
