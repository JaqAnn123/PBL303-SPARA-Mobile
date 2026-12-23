<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class ApiLoginAuditTest extends TestCase
{
    use RefreshDatabase;

    public function test_successful_api_login_is_recorded_in_audit_logs(): void
    {
        $user = User::create([
            'id_number' => 19900001,
            'name' => 'Test User',
            'email' => 'test@example.com',
            'phone_number' => '081234567890',
            'password' => Hash::make('secret-password'),
            'role' => 'student',
        ]);

        $this->postJson('/api/login', [
            'id_number' => $user->id_number,
            'password' => 'secret-password',
        ])->assertOk();

        $this->assertDatabaseHas('audit_logs', [
            'actor' => (string) $user->id_number,
            'event_type' => 'AUTHENTICATION',
            'action' => 'LOGIN',
            'result' => 'SUCCESS',
            'ip_address' => '127.0.0.1',
        ]);
    }

    public function test_failed_api_login_is_recorded_in_audit_logs(): void
    {
        User::create([
            'id_number' => 19900002,
            'name' => 'Test User',
            'email' => 'test2@example.com',
            'phone_number' => '081234567890',
            'password' => Hash::make('secret-password'),
            'role' => 'student',
        ]);

        $this->postJson('/api/login', [
            'id_number' => 19900002,
            'password' => 'wrong-password',
        ])->assertUnauthorized();

        $this->assertDatabaseHas('audit_logs', [
            'actor' => '19900002',
            'event_type' => 'AUTHENTICATION',
            'action' => 'LOGIN',
            'result' => 'FAILURE',
            'ip_address' => '127.0.0.1',
        ]);
    }
}
