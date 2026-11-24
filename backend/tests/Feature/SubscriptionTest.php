<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Subscription;
use App\Models\Transaction;
use App\Models\User;
use App\Services\SubscriptionService;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SubscriptionTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_list_only_own_subscriptions(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $catA = Category::factory()->create(['user_id' => $userA->id]);
        $catB = Category::factory()->create(['user_id' => $userB->id]);

        Subscription::factory()->create(['user_id' => $userA->id, 'category_id' => $catA->id, 'name' => 'Netflix User A']);
        Subscription::factory()->create(['user_id' => $userB->id, 'category_id' => $catB->id, 'name' => 'Spotify User B']);

        Sanctum::actingAs($userA);

        $response = $this->getJson('/api/v1/subscriptions');

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $names = collect($response->json('data'))->pluck('name');
        $this->assertTrue($names->contains('Netflix User A'));
        $this->assertFalse($names->contains('Spotify User B'));
    }

    public function test_user_can_create_subscription_with_custom_reminder_days(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/subscriptions', [
            'category_id' => $cat->id,
            'name' => 'ChatGPT Plus',
            'cost' => 330000,
            'billing_cycle' => 'monthly',
            'start_date' => '2026-11-01',
            'next_billing_date' => '2026-12-01',
            'reminder_days_before' => 3,
            'notes' => 'Riset tesis AI',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.name', 'ChatGPT Plus')
            ->assertJsonPath('data.normalized_monthly_cost', 330000);

        $this->assertDatabaseHas('subscriptions', [
            'user_id' => $user->id,
            'name' => 'ChatGPT Plus',
        ]);

        // Verifikasi reminder terjadwal otomatis
        $sub = Subscription::where('name', 'ChatGPT Plus')->first();
        $this->assertDatabaseHas('reminders', [
            'subscription_id' => $sub->id,
            'status' => 'scheduled',
        ]);
    }

    public function test_subscription_monthly_cost_normalization_calculation(): void
    {
        $service = app(SubscriptionService::class);

        // Weekly: cost * 52 / 12
        $this->assertEquals(433.33, $service->calculateNormalizedMonthlyCost(100, 'weekly'));

        // Monthly: cost * 1
        $this->assertEquals(150000.00, $service->calculateNormalizedMonthlyCost(150000, 'monthly'));

        // Quarterly: cost / 3
        $this->assertEquals(100000.00, $service->calculateNormalizedMonthlyCost(300000, 'quarterly'));

        // Yearly: cost / 12
        $this->assertEquals(100000.00, $service->calculateNormalizedMonthlyCost(1200000, 'yearly'));
    }

    public function test_calculate_next_billing_date_month_end_and_leap_year_safe(): void
    {
        $service = app(SubscriptionService::class);

        // Kasus akhir bulan: 31 Januari -> akhir Februari (tidak overflow ke Maret!)
        $jan31 = Carbon::parse('2026-01-31');
        $febNext = $service->calculateNextBillingDate($jan31, 'monthly');
        $this->assertEquals('2026-02-28', $febNext->format('Y-m-d'));

        // Kasus tahun kabisat: 31 Januari 2028 (kabisat) -> 29 Februari 2028
        $jan31Leap = Carbon::parse('2028-01-31');
        $febNextLeap = $service->calculateNextBillingDate($jan31Leap, 'monthly');
        $this->assertEquals('2028-02-29', $febNextLeap->format('Y-m-d'));

        // Kasus mingguan: 2026-11-24 + 1 week -> 2026-12-01
        $nov24 = Carbon::parse('2026-11-24');
        $weekNext = $service->calculateNextBillingDate($nov24, 'weekly');
        $this->assertEquals('2026-12-01', $weekNext->format('Y-m-d'));
    }

    public function test_user_can_mark_subscription_as_paid_and_it_creates_expense_transaction(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $sub = Subscription::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'name' => 'Spotify Premium',
            'cost' => 54990,
            'billing_cycle' => 'monthly',
            'next_billing_date' => '2026-11-25',
        ]);

        Sanctum::actingAs($user);

        $response = $this->postJson("/api/v1/subscriptions/{$sub->id}/pay", [
            'payment_date' => '2026-11-24',
            'payment_method' => 'BCA Virtual Account',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.transaction.amount', 54990)
            ->assertJsonPath('data.subscription.next_billing_date', '2026-12-25');

        // Verifikasi transaksi pengeluaran baru tercatat di database
        $this->assertDatabaseHas('transactions', [
            'user_id' => $user->id,
            'subscription_id' => $sub->id,
            'type' => 'expense',
            'amount' => '54990.00',
        ]);
        $tx = Transaction::where('subscription_id', $sub->id)->first();
        $this->assertNotNull($tx);
        $this->assertEquals('2026-11-25', Carbon::parse($tx->subscription_due_date)->format('Y-m-d'));

        // Verifikasi subscription diperbarui tanggalnya
        $sub->refresh();
        $this->assertEquals('2026-12-25', $sub->next_billing_date->format('Y-m-d'));
    }

    public function test_mark_as_paid_prevents_duplicate_payment_for_same_cycle(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $sub = Subscription::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'cost' => 50000,
            'billing_cycle' => 'monthly',
            'next_billing_date' => '2026-11-25',
        ]);

        // Catat transaksi pembayaran pertama secara manual
        Transaction::create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'subscription_id' => $sub->id,
            'amount' => 50000,
            'type' => 'expense',
            'description' => 'Pembayaran awal',
            'transaction_date' => '2026-11-24',
            'subscription_due_date' => '2026-11-25',
            'payment_method' => 'Cash',
        ]);

        Sanctum::actingAs($user);

        // Percobaan bayar ulang untuk siklus yang sama (2026-11-25)
        $response = $this->postJson("/api/v1/subscriptions/{$sub->id}/pay");

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['payment']);
    }

    public function test_user_cannot_pay_other_user_subscription(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $catB = Category::factory()->create(['user_id' => $userB->id]);
        $subB = Subscription::factory()->create([
            'user_id' => $userB->id,
            'category_id' => $catB->id,
        ]);

        Sanctum::actingAs($userA);

        $response = $this->postJson("/api/v1/subscriptions/{$subB->id}/pay");

        $response->assertStatus(403);
    }
}
