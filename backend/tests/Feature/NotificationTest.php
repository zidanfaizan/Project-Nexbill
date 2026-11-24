<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Reminder;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NotificationTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_list_subscription_notifications(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $sub = Subscription::factory()->create(['user_id' => $user->id, 'category_id' => $cat->id, 'name' => 'Canva Pro']);

        $reminder = Reminder::create([
            'subscription_id' => $sub->id,
            'remind_at' => now()->addDays(2),
            'status' => 'scheduled',
        ]);

        Sanctum::actingAs($user);

        $response = $this->getJson('/api/v1/notifications');

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $names = collect($response->json('data'))->pluck('subscription_name');
        $this->assertTrue($names->contains('Canva Pro'));
    }

    public function test_user_can_mark_notification_as_read(): void
    {
        $user = User::factory()->create();
        $cat = Category::factory()->create(['user_id' => $user->id]);
        $sub = Subscription::factory()->create(['user_id' => $user->id, 'category_id' => $cat->id]);

        $reminder = Reminder::create([
            'subscription_id' => $sub->id,
            'remind_at' => now()->addDays(2),
            'status' => 'scheduled',
        ]);

        Sanctum::actingAs($user);

        $response = $this->patchJson("/api/v1/notifications/{$reminder->id}/read");

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.is_read', true);

        $reminder->refresh();
        $this->assertNotNull($reminder->read_at);
    }

    public function test_user_cannot_read_other_user_notification(): void
    {
        $userA = User::factory()->create();
        $userB = User::factory()->create();
        $catB = Category::factory()->create(['user_id' => $userB->id]);
        $subB = Subscription::factory()->create(['user_id' => $userB->id, 'category_id' => $catB->id]);

        $reminderB = Reminder::create([
            'subscription_id' => $subB->id,
            'remind_at' => now()->addDays(2),
            'status' => 'scheduled',
        ]);

        Sanctum::actingAs($userA);

        $response = $this->patchJson("/api/v1/notifications/{$reminderB->id}/read");

        $response->assertStatus(403);
    }
}
