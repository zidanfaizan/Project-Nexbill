<?php

namespace App\Services;

use App\Models\Category;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    /**
     * Default financial categories yang otomatis diberikan kepada akun baru.
     */
    protected array $defaultCategories = [
        ['name' => 'Makanan & Minuman', 'type' => 'expense', 'icon' => 'restaurant', 'color' => '#F59E0B'],
        ['name' => 'Transportasi', 'type' => 'expense', 'icon' => 'directions_car', 'color' => '#10B981'],
        ['name' => 'Belanja', 'type' => 'expense', 'icon' => 'shopping_bag', 'color' => '#EC4899'],
        ['name' => 'Pendidikan', 'type' => 'expense', 'icon' => 'school', 'color' => '#8B5CF6'],
        ['name' => 'Hiburan', 'type' => 'expense', 'icon' => 'movie', 'color' => '#6366F1'],
        ['name' => 'Langganan Digital', 'type' => 'expense', 'icon' => 'subscriptions', 'color' => '#2563EB'],
        ['name' => 'Gaji', 'type' => 'income', 'icon' => 'payments', 'color' => '#16A34A'],
        ['name' => 'Pemasukan Lainnya', 'type' => 'income', 'icon' => 'savings', 'color' => '#059669'],
        ['name' => 'Pengeluaran Lainnya', 'type' => 'expense', 'icon' => 'more_horiz', 'color' => '#64748B'],
    ];

    /**
     * Mendaftarkan pengguna baru dan men-seed kategori bawaan secara atomik.
     */
    public function register(array $data): array
    {
        return DB::transaction(function () use ($data) {
            $user = User::create([
                'name' => $data['name'],
                'email' => $data['email'],
                'password' => Hash::make($data['password']),
                'currency' => $data['currency'] ?? 'IDR',
                'email_reminder_enabled' => false,
            ]);

            // Seed default categories for this user
            foreach ($this->defaultCategories as $categoryData) {
                Category::create([
                    'user_id' => $user->id,
                    'name' => $categoryData['name'],
                    'type' => $categoryData['type'],
                    'icon' => $categoryData['icon'],
                    'color' => $categoryData['color'],
                ]);
            }

            $token = $user->createToken('auth_token')->plainTextToken;

            return [
                'user' => $user,
                'token' => $token,
            ];
        });
    }

    /**
     * Melakukan verifikasi login dan menghasilkan token Sanctum baru.
     */
    public function login(array $credentials): array
    {
        $user = User::where('email', $credentials['email'])->first();

        if (! $user || ! Hash::check($credentials['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Kredensial yang diberikan tidak cocok dengan data kami.'],
            ]);
        }

        // Auto-seed default categories if user has none
        if (Category::where('user_id', $user->id)->count() === 0) {
            foreach ($this->defaultCategories as $categoryData) {
                Category::create([
                    'user_id' => $user->id,
                    'name' => $categoryData['name'],
                    'type' => $categoryData['type'],
                    'icon' => $categoryData['icon'],
                    'color' => $categoryData['color'],
                ]);
            }
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    /**
     * Menghapus token saat pengguna logout.
     */
    public function logout(User $user): void
    {
        $user->currentAccessToken()->delete();
    }
}
