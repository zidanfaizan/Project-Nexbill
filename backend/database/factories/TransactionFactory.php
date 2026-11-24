<?php

namespace Database\Factories;

use App\Models\Category;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class TransactionFactory extends Factory
{
    protected $model = Transaction::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'category_id' => Category::factory(),
            'subscription_id' => null,
            'amount' => fake()->randomFloat(2, 10000, 500000),
            'type' => 'expense',
            'description' => fake()->sentence(3),
            'transaction_date' => now()->format('Y-m-d'),
            'subscription_due_date' => null,
            'payment_method' => 'Cash',
            'notes' => fake()->optional()->sentence(),
        ];
    }
}
