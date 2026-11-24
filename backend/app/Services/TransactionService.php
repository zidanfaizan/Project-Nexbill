<?php

namespace App\Services;

use App\Models\Transaction;
use App\Models\User;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

class TransactionService
{
    /**
     * Mengambil daftar transaksi milik pengguna dengan filter dinamis dan pagination.
     */
    public function getTransactions(User $user, array $filters = []): LengthAwarePaginator
    {
        $query = Transaction::with('category')
            ->where('user_id', $user->id);

        if (! empty($filters['type'])) {
            $query->where('type', $filters['type']);
        }

        if (! empty($filters['category_id'])) {
            $query->where('category_id', $filters['category_id']);
        }

        if (! empty($filters['start_date'])) {
            $query->where('transaction_date', '>=', $filters['start_date']);
        }

        if (! empty($filters['end_date'])) {
            $query->where('transaction_date', '<=', $filters['end_date']);
        }

        if (! empty($filters['search'])) {
            $search = $filters['search'];
            $query->where(function ($q) use ($search) {
                $q->where('description', 'like', "%{$search}%")
                  ->orWhere('notes', 'like', "%{$search}%");
            });
        }

        if (! empty($filters['subscription_id'])) {
            $query->where('subscription_id', $filters['subscription_id']);
        }

        $perPage = isset($filters['per_page']) ? (int) $filters['per_page'] : 20;

        return $query->orderBy('transaction_date', 'desc')
            ->orderBy('id', 'desc')
            ->paginate($perPage);
    }

    /**
     * Membuat transaksi keuangan baru.
     */
    public function createTransaction(User $user, array $data): Transaction
    {
        return Transaction::create([
            'user_id' => $user->id,
            'category_id' => $data['category_id'],
            'subscription_id' => $data['subscription_id'] ?? null,
            'amount' => $data['amount'],
            'type' => $data['type'],
            'description' => $data['description'],
            'transaction_date' => $data['transaction_date'],
            'subscription_due_date' => $data['subscription_due_date'] ?? null,
            'payment_method' => $data['payment_method'],
            'notes' => $data['notes'] ?? null,
        ])->load('category');
    }

    /**
     * Memperbarui transaksi keuangan.
     */
    public function updateTransaction(Transaction $transaction, array $data): Transaction
    {
        $transaction->update($data);
        return $transaction->load('category');
    }

    /**
     * Menghapus transaksi secara soft delete.
     */
    public function deleteTransaction(Transaction $transaction): void
    {
        $transaction->delete();
    }
}
