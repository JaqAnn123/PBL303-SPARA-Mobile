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

    public function test_wrong_password_returns_a_specific_message_and_is_audited(): void
    {
        $user = User::create([
            'id_number' => 19900002,
            'name' => 'Test User',
            'email' => 'test2@example.com',
            'phone_number' => '081234567890',
            'password' => Hash::make('secret-password'),
            'role' => 'student',
        ]);

        $this->postJson('/api/login', [
            'id_number' => $user->id_number,
            'password' => 'wrong-password',
        ])->assertUnauthorized()
            ->assertJsonPath('message', 'Kata sandi salah. Silakan coba lagi.');

        $this->assertDatabaseHas('audit_logs', [
            'actor' => '19900002',
            'event_type' => 'AUTHENTICATION',
            'action' => 'LOGIN',
            'result' => 'FAILURE',
            'ip_address' => '127.0.0.1',
        ]);
    }

    public function test_unknown_user_returns_a_specific_message_and_is_audited(): void
    {
        $this->postJson('/api/login', [
            'id_number' => 19900003,
            'password' => 'secret-password',
        ])->assertUnauthorized()
            ->assertJsonPath(
                'message',
                'Pengguna tidak ditemukan. Periksa kembali Nomor Induk Anda.'
            );

        $this->assertDatabaseHas('audit_logs', [
            'actor' => '19900003',
            'event_type' => 'AUTHENTICATION',
            'action' => 'LOGIN',
            'result' => 'FAILURE',
            'ip_address' => '127.0.0.1',
        ]);
    }
}
