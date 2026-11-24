<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CategoryTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_list_only_own_categories(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();

        Category::factory()->create(['user_id' => $userA->id, 'name' => 'Kategori A']);
        Category::factory()->create(['user_id' => $userB->id, 'name' => 'Kategori B']);

        Sanctum::actingAs($userA);

        $response = $this->getJson('/api/v1/categories');

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $names = collect($response->json('data'))->pluck('name');
        $this->assertTrue($names->contains('Kategori A'));
        $this->assertFalse($names->contains('Kategori B'));
    }

    public function test_user_can_filter_categories_by_type(): void
    {
        $user = User::factory()->create();
        Category::factory()->create(['user_id' => $user->id, 'name' => 'Gaji', 'type' => 'income']);
        Category::factory()->create(['user_id' => $user->id, 'name' => 'Makan', 'type' => 'expense']);

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/v1/categories?type=income');

        $response->assertStatus(200);
        $names = collect($response->json('data'))->pluck('name');
        $this->assertTrue($names->contains('Gaji'));
        $this->assertFalse($names->contains('Makan'));
    }

    public function test_user_can_create_new_category(): void
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/categories', [
            'name' => 'Freelance',
            'type' => 'income',
            'icon' => 'laptop',
            'color' => '#10B981',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.name', 'Freelance')
            ->assertJsonPath('data.user_id', $user->id);

        $this->assertDatabaseHas('categories', [
            'user_id' => $user->id,
            'name' => 'Freelance',
        ]);
    }

    public function test_user_can_update_own_category(): void
    {
        $user = User::factory()->create();
        $category = Category::factory()->create(['user_id' => $user->id, 'name' => 'Old Name']);

        Sanctum::actingAs($user);

        $response = $this->putJson("/api/v1/categories/{$category->id}", [
            'name' => 'New Name',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.name', 'New Name');

        $this->assertDatabaseHas('categories', [
            'id' => $category->id,
            'name' => 'New Name',
        ]);
    }

    public function test_user_can_soft_delete_own_category(): void
    {
        $user = User::factory()->create();
        $category = Category::factory()->create(['user_id' => $user->id]);

        Sanctum::actingAs($user);

        $response = $this->deleteJson("/api/v1/categories/{$category->id}");

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $this->assertSoftDeleted('categories', ['id' => $category->id]);
    }

    public function test_user_cannot_view_other_user_category(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $categoryB = Category::factory()->create(['user_id' => $userB->id]);

        Sanctum::actingAs($userA);

        $response = $this->getJson("/api/v1/categories/{$categoryB->id}");

        $response->assertStatus(403);
    }

    public function test_user_cannot_update_other_user_category(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $categoryB = Category::factory()->create(['user_id' => $userB->id]);

        Sanctum::actingAs($userA);

        $response = $this->putJson("/api/v1/categories/{$categoryB->id}", [
            'name' => 'Hacked Name',
        ]);

        $response->assertStatus(403);
    }

    public function test_user_cannot_delete_other_user_category(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $categoryB = Category::factory()->create(['user_id' => $userB->id]);

        Sanctum::actingAs($userA);

        $response = $this->deleteJson("/api/v1/categories/{$categoryB->id}");

        $response->assertStatus(403);
    }
}
