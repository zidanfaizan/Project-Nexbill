<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class HealthCheckTest extends TestCase
{
    use RefreshDatabase;

    public function test_health_endpoint_returns_ok_and_connected_database(): void
    {
        $response = $this->getJson('/api/v1/health');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
                'status' => 'ok',
                'database' => 'connected',
            ])
            ->assertJsonStructure([
                'success',
                'status',
                'app',
                'environment',
                'database',
                'timestamp',
            ]);
    }

    public function test_laravel_up_healthcheck_returns_200(): void
    {
        $response = $this->get('/up');

        $response->assertStatus(200);
    }
}
