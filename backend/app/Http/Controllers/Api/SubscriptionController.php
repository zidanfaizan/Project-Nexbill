<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Subscription\PaySubscriptionRequest;
use App\Http\Requests\Subscription\StoreSubscriptionRequest;
use App\Http\Requests\Subscription\UpdateSubscriptionRequest;
use App\Http\Resources\SubscriptionResource;
use App\Http\Resources\TransactionResource;
use App\Models\Subscription;
use App\Services\SubscriptionService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class SubscriptionController extends Controller
{
    public function __construct(
        protected SubscriptionService $subscriptionService
    ) {}

    /**
     * Menampilkan daftar seluruh langganan pengguna.
     */
    public function index(Request $request): JsonResponse
    {
        Gate::authorize('viewAny', Subscription::class);

        $filters = $request->only(['status', 'category_id']);
        $subscriptions = $this->subscriptionService->getSubscriptions($request->user(), $filters);

        return response()->json([
            'success' => true,
            'data' => SubscriptionResource::collection($subscriptions),
        ], 200);
    }

    /**
     * Mendaftarkan langganan baru.
     */
    public function store(StoreSubscriptionRequest $request): JsonResponse
    {
        Gate::authorize('create', Subscription::class);

        $subscription = $this->subscriptionService->createSubscription($request->user(), $request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Langganan berhasil ditambahkan.',
            'data' => new SubscriptionResource($subscription),
        ], 201);
    }

    /**
     * Menampilkan rincian detail satu langganan.
     */
    public function show(Subscription $subscription): JsonResponse
    {
        Gate::authorize('view', $subscription);

        return response()->json([
            'success' => true,
            'data' => new SubscriptionResource($subscription->load(['category', 'transactions'])),
        ], 200);
    }

    /**
     * Memperbarui data langganan.
     */
    public function update(UpdateSubscriptionRequest $request, Subscription $subscription): JsonResponse
    {
        Gate::authorize('update', $subscription);

        $updated = $this->subscriptionService->updateSubscription($subscription, $request->validated());

        return response()->json([
            'success' => true,
            'message' => 'Data langganan berhasil diperbarui.',
            'data' => new SubscriptionResource($updated),
        ], 200);
    }

    /**
     * Menghapus langganan (soft delete).
     */
    public function destroy(Subscription $subscription): JsonResponse
    {
        Gate::authorize('delete', $subscription);

        $this->subscriptionService->deleteSubscription($subscription);

        return response()->json([
            'success' => true,
            'message' => 'Langganan berhasil dihapus.',
        ], 200);
    }

    /**
     * Menandai langganan sudah dibayar untuk siklus berjalan ("Mark as Paid").
     */
    public function pay(PaySubscriptionRequest $request, Subscription $subscription): JsonResponse
    {
        Gate::authorize('pay', $subscription);

        $result = $this->subscriptionService->paySubscription(
            $request->user(),
            $subscription,
            $request->validated()
        );

        return response()->json([
            'success' => true,
            'message' => "Pembayaran langganan {$subscription->name} berhasil dicatat.",
            'data' => [
                'transaction' => new TransactionResource($result['transaction']),
                'subscription' => new SubscriptionResource($result['subscription']),
            ],
        ], 200);
    }

    /**
     * Menampilkan riwayat pembayaran yang terafiliasi dengan langganan ini.
     */
    public function payments(Subscription $subscription): JsonResponse
    {
        Gate::authorize('view', $subscription);

        $payments = $subscription->transactions()
            ->with('category')
            ->orderBy('transaction_date', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => TransactionResource::collection($payments),
        ], 200);
    }
}
