<?php

namespace App\Policies;

use App\Models\Subscription;
use App\Models\User;

class SubscriptionPolicy
{
    /**
     * Tentukan apakah pengguna dapat melihat daftar langganan.
     */
    public function viewAny(User $user): bool
    {
        return true;
    }

    /**
     * Tentukan apakah pengguna dapat melihat detail langganan.
     */
    public function view(User $user, Subscription $subscription): bool
    {
        return $user->id === $subscription->user_id;
    }

    /**
     * Tentukan apakah pengguna dapat membuat langganan baru.
     */
    public function create(User $user): bool
    {
        return true;
    }

    /**
     * Tentukan apakah pengguna dapat memperbarui langganan.
     */
    public function update(User $user, Subscription $subscription): bool
    {
        return $user->id === $subscription->user_id;
    }

    /**
     * Tentukan apakah pengguna dapat menghapus langganan.
     */
    public function delete(User $user, Subscription $subscription): bool
    {
        return $user->id === $subscription->user_id;
    }

    /**
     * Tentukan apakah pengguna dapat mengeksekusi pembayaran langganan.
     */
    public function pay(User $user, Subscription $subscription): bool
    {
        return $user->id === $subscription->user_id;
    }
}
