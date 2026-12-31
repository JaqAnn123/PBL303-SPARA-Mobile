<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class ApiTokenRefreshTest extends TestCase
{
    use RefreshDatabase;

    public function test_expired_access_token_can_be_refreshed_within_the_refresh_window(): void
    {
        config(['jwt.ttl' => 1, 'jwt.blacklist_grace_period' => 0]);
        app('tymon.jwt.manager')->getBlacklist()->setGracePeriod(0);

        $user = User::create([
            'id_number' => 19900010,
            'name' => 'Refresh Test User',
            'email' => 'refresh-test@example.com',
            'phone_number' => '081234567890',
            'password' => Hash::make('secret-password'),
            'role' => 'student',
        ]);

        $oldToken = $this->postJson('/api/login', [
            'id_number' => $user->id_number,
            'password' => 'secret-password',
        ])->assertOk()->json('access_token');

        $this->travel(2)->minutes();

        $newToken = $this->withToken($oldToken)
            ->postJson('/api/refresh')
            ->assertOk()
            ->assertJsonStructure([
                'access_token',
                'token_type',
                'expires_in',
                'user',
            ])
            ->json('access_token');

        $this->assertNotSame($oldToken, $newToken);
        $this->withToken($newToken)->getJson('/api/me')->assertOk();
        auth('api')->forgetUser()->unsetToken();
        $this->withToken($oldToken)->getJson('/api/me')->assertUnauthorized();
    }

    public function test_refresh_requires_a_valid_refreshable_token(): void
    {
        $this->postJson('/api/refresh')->assertUnauthorized();
    }
}
