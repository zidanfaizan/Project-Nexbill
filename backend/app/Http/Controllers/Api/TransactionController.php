<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Transaction\StoreTransactionRequest;
use App\Http\Requests\Transaction\UpdateTransactionRequest;
use App\Http\Resources\TransactionResource;
use App\Models\Transaction;
use App\Services\TransactionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class TransactionController extends Controller
{
    public function __construct(
        protected TransactionService $transactionService
    ) {}

    /**
     * Menampilkan daftar transaksi pengguna dengan filter dan pagination.
     */
    public function index(Request $request): JsonResponse
    {
        Gate::authorize('viewAny', Transaction::class);

        $filters = $request->only([
            'type',
            'category_id',
            'start_date',
            'end_date',
            'search',
            'subscription_id',
            'per_page',
        ]);

        $paginator = $this->transactionService->getTransactions($request->user(), $filters);

        return response()->json([
            'success' => true,
            'data' => TransactionResource::collection($paginator->items()),
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ],
        ], 200);
    }

    /**
     * Mencatat transaksi baru.
     */
    public function store(StoreTransactionRequest $request): JsonResponse
    {
        Gate::authorize('create', Transaction::class);

        $transaction = $this->transactionService->createTransaction($request->user(), $request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dicatat.',
            'data' => new TransactionResource($transaction),
        ], 201);
    }

    /**
     * Menampilkan detail satu transaksi.
     */
    public function show(Transaction $transaction): JsonResponse
    {
        Gate::authorize('view', $transaction);

        return response()->json([
            'success' => true,
            'data' => new TransactionResource($transaction->load('category')),
        ], 200);
    }

    /**
     * Memperbarui data transaksi.
     */
    public function update(UpdateTransactionRequest $request, Transaction $transaction): JsonResponse
    {
        Gate::authorize('update', $transaction);

        $updatedTransaction = $this->transactionService->updateTransaction($transaction, $request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil diperbarui.',
            'data' => new TransactionResource($updatedTransaction),
        ], 200);
    }

    /**
     * Menghapus transaksi.
     */
    public function destroy(Transaction $transaction): JsonResponse
    {
        Gate::authorize('delete', $transaction);

        $this->transactionService->deleteTransaction($transaction);

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dihapus.',
        ], 200);
    }
}
