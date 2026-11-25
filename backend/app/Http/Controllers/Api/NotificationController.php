<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ReminderResource;
use App\Models\Reminder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NotificationController extends Controller
{
    /**
     * Menampilkan daftar seluruh pengingat / notifikasi milik langganan pengguna.
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $request->user()->id;

        $notifications = Reminder::with('subscription')
            ->whereHas('subscription', function ($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->orderBy('remind_at', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => ReminderResource::collection($notifications),
        ], 200);
    }

    /**
     * Menandai notifikasi sebagai telah dibaca (read).
     */
    public function markAsRead(Reminder $notification): JsonResponse
    {
        Gate::authorize('update', $notification);

        $notification->update(['read_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Notifikasi ditandai telah dibaca.',
            'data' => new ReminderResource($notification->load('subscription')),
        ], 200);
    }

    /**
     * Menandai semua notifikasi pengguna sebagai telah dibaca.
     */
    public function markAllAsRead(Request $request): JsonResponse
    {
        $userId = $request->user()->id;

        Reminder::whereHas('subscription', function ($query) use ($userId) {
            $query->where('user_id', $userId);
        })->whereNull('read_at')->update(['read_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Semua notifikasi ditandai telah dibaca.',
        ], 200);
    }
}
