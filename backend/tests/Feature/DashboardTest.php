<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Subscription;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use RefreshDatabase;

    public function test_dashboard_summary_returns_accurate_income_expense_and_balance(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);

        $today = now()->format('Y-m-d');

        // Income: 5.000.000
        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'amount' => 5000000,
            'type' => 'income',
            'transaction_date' => $today,
        ]);

        // Expense: 1.500.000
        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'amount' => 1500000,
            'type' => 'expense',
            'transaction_date' => $today,
        ]);

        // Langganan Aktif: Rp 100.000 / bulan
        // *CATATAN ZERO DOUBLE-COUNTING*: Biaya langganan ini hanya dilaporkan sebagai estimasi komitmen,
        // TIDAK BOLEH mengurangi net_balance atau menambah total_expense sebelum ditandai sudah dibayar!
        Subscription::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'cost' => 100000,
            'billing_cycle' => 'monthly',
            'status' => 'active',
        ]);

        Sanctum::actingAs($user);

        $month = now()->format('m');
        $year = now()->format('Y');

        $response = $this->getJson("/api/v1/dashboard?month={$month}&year={$year}");

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.total_income', 5000000)
            ->assertJsonPath('data.total_expense', 1500000)
            ->assertJsonPath('data.net_balance', 3500000)
            ->assertJsonPath('data.active_subscriptions_count', 1)
            ->assertJsonPath('data.estimated_monthly_subscription_cost', 100000);
    }

    public function test_dashboard_expense_trend_returns_six_months(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->getJson('/api/v1/analytics/expenses?months=6');

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $data = $response->json('data');
        $this->assertCount(6, $data);
        $this->assertArrayHasKey('month', $data[0]);
        $this->assertArrayHasKey('income', $data[0]);
        $this->assertArrayHasKey('expense', $data[0]);
    }

    public function test_dashboard_category_distribution_returns_percentages(): void
    {
        $user = User::factory()->create();
        $cat1 = Category::factory()->create(['user_id' => $user->id, 'name' => 'Makanan']);
        $cat2 = Category::factory()->create(['user_id' => $user->id, 'name' => 'Transport']);

        $today = now()->format('Y-m-d');

        // Makanan: 75.000 (75%)
        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat1->id,
            'amount' => 75000,
            'type' => 'expense',
            'transaction_date' => $today,
        ]);

        // Transport: 25.000 (25%)
        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat2->id,
            'amount' => 25000,
            'type' => 'expense',
            'transaction_date' => $today,
        ]);

        Sanctum::actingAs($user);

        $month = now()->format('m');
        $year = now()->format('Y');

        $response = $this->getJson("/api/v1/analytics/categories?month={$month}&year={$year}");

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $data = collect($response->json('data'));
        $makanan = $data->firstWhere('name', 'Makanan');
        $transport = $data->firstWhere('name', 'Transport');

        $this->assertEquals(75000, $makanan['total']);
        $this->assertEquals(75.0, $makanan['percentage']);
        $this->assertEquals(25000, $transport['total']);
        $this->assertEquals(25.0, $transport['percentage']);
    }
}
