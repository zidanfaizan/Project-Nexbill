<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Transaction;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class TransactionTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_create_income_and_expense_transaction(): void
    {
        $user = User::factory()->create();
        $category = Category::factory()->create(['user_id' => $user->id, 'type' => 'expense']);

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/transactions', [
            'category_id' => $category->id,
            'amount' => 45000.50,
            'type' => 'expense',
            'description' => 'Makan Siang Nasi Padang',
            'transaction_date' => '2026-11-24',
            'payment_method' => 'Cash',
            'notes' => 'Bersama rekan kerja',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.amount', 45000.50)
            ->assertJsonPath('data.description', 'Makan Siang Nasi Padang')
            ->assertJsonPath('data.user_id', $user->id);

        $this->assertDatabaseHas('transactions', [
            'user_id' => $user->id,
            'amount' => '45000.50',
            'description' => 'Makan Siang Nasi Padang',
        ]);
    }

    public function test_user_cannot_create_transaction_with_other_user_category(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $categoryB = Category::factory()->create(['user_id' => $userB->id]);

        Sanctum::actingAs($userA);

        $response = $this->postJson('/api/v1/transactions', [
            'category_id' => $categoryB->id,
            'amount' => 50000,
            'type' => 'expense',
            'description' => 'Fraud attempt',
            'transaction_date' => '2026-11-24',
            'payment_method' => 'Cash',
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['category_id']);
    }

    public function test_user_can_filter_transactions_by_type_category_and_date(): void
    {
        $user = User::factory()->create();
        $cat1 = Category::factory()->create(['user_id' => $user->id, 'name' => 'Makan']);
        $cat2 = Category::factory()->create(['user_id' => $user->id, 'name' => 'Transport']);

        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat1->id,
            'type' => 'expense',
            'transaction_date' => '2026-11-20',
            'description' => 'Makan Bakso',
        ]);

        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat2->id,
            'type' => 'expense',
            'transaction_date' => '2026-11-22',
            'description' => 'Bensin Motor',
        ]);

        Sanctum::actingAs($user);

        // Filter by category_id
        $res = $this->getJson("/api/v1/transactions?category_id={$cat1->id}");
        $res->assertStatus(200);
        $descriptions = collect($res->json('data'))->pluck('description');
        $this->assertTrue($descriptions->contains('Makan Bakso'));
        $this->assertFalse($descriptions->contains('Bensin Motor'));

        // Filter by start_date
        $resDate = $this->getJson('/api/v1/transactions?start_date=2026-11-21');
        $resDate->assertStatus(200);
        $dateDesc = collect($resDate->json('data'))->pluck('description');
        $this->assertTrue($dateDesc->contains('Bensin Motor'));
        $this->assertFalse($dateDesc->contains('Makan Bakso'));
    }

    public function test_user_can_search_transactions_by_description(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);

        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'description' => 'Beli Keyboard Mechanical',
        ]);

        Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'description' => 'Tagihan Listrik',
        ]);

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/v1/transactions?search=Keyboard');
        $response->assertStatus(200);
        $desc = collect($response->json('data'))->pluck('description');
        $this->assertTrue($desc->contains('Beli Keyboard Mechanical'));
        $this->assertFalse($desc->contains('Tagihan Listrik'));
    }

    public function test_user_can_update_own_transaction(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $tx = Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
            'amount' => 10000,
        ]);

        Sanctum::actingAs($user);

        $response = $this->putJson("/api/v1/transactions/{$tx->id}", [
            'amount' => 15000,
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.amount', 15000);

        $this->assertDatabaseHas('transactions', [
            'id' => $tx->id,
            'amount' => '15000.00',
        ]);
    }

    public function test_user_can_soft_delete_own_transaction(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $tx = Transaction::factory()->create([
            'user_id' => $user->id,
            'category_id' => $cat->id,
        ]);

        Sanctum::actingAs($user);

        $response = $this->deleteJson("/api/v1/transactions/{$tx->id}");

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $this->assertSoftDeleted('transactions', ['id' => $tx->id]);
    }

    public function test_user_cannot_view_or_modify_other_user_transaction(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $catB = Category::factory()->create(['user_id' => $userB->id]);
        $txB = Transaction::factory()->create([
            'user_id' => $userB->id,
            'category_id' => $catB->id,
        ]);

        Sanctum::actingAs($userA);

        // View attempt
        $resView = $this->getJson("/api/v1/transactions/{$txB->id}");
        $resView->assertStatus(403);

        // Update attempt
        $resUpdate = $this->putJson("/api/v1/transactions/{$txB->id}", [
            'amount' => 999999,
        ]);
        $resUpdate->assertStatus(403);

        // Delete attempt
        $resDelete = $this->deleteJson("/api/v1/transactions/{$txB->id}");
        $resDelete->assertStatus(403);
    }
}
