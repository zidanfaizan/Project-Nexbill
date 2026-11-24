<?php

namespace Database\Factories;

use App\Models\Category;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class SubscriptionFactory extends Factory
{
    protected $model = Subscription::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'category_id' => Category::factory(),
            'name' => fake()->words(2, true),
            'cost' => fake()->randomFloat(2, 20000, 300000),
            'billing_cycle' => 'monthly',
            'start_date' => now()->format('Y-m-d'),
            'next_billing_date' => now()->addMonth()->format('Y-m-d'),
            'reminder_days_before' => 3,
            'auto_renew' => true,
            'status' => 'active',
            'notes' => fake()->optional()->sentence(),
        ];
    }
}
