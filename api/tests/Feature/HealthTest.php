<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Exceptions;
use Illuminate\Support\Facades\Redis;
use RuntimeException;
use Tests\TestCase;

class HealthTest extends TestCase
{
    public function test_reports_that_database_and_redis_are_up(): void
    {
        Redis::shouldReceive('ping')->once()->andReturn(true);

        $this->getJson('/api/health')
            ->assertOk()
            ->assertJsonPath('status', 'ok')
            ->assertJsonPath('details.database.status', 'up');
    }

    public function test_returns_503_when_database_is_down(): void
    {
        Exceptions::fake();
        Redis::shouldReceive('ping')->once()->andReturn(true);
        DB::shouldReceive('select')->once()->andThrow(new RuntimeException('нет связи'));

        $this->getJson('/api/health')
            ->assertServiceUnavailable()
            ->assertJsonPath('details.database.status', 'down');
    }

    public function test_guest_has_no_access_to_user(): void
    {
        $this->getJson('/api/user')->assertUnauthorized();
    }
}
