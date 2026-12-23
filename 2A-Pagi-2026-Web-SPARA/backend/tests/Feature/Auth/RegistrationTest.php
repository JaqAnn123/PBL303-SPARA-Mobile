<?php

namespace Tests\Feature\Auth;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class RegistrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_registration_screen_can_be_rendered()
    {
        $response = $this->get('/register');

        $response->assertStatus(200);
    }

    public function test_new_users_can_register()
    {
        DB::table('departments')->insert([
            'department_id' => 1,
            'department_name' => 'Test Department',
            'created_at' => now(),
            'updated_at' => now(),
        ]);
        DB::table('study_programs')->insert([
            'study_program_id' => 101,
            'study_program_name' => 'Test Program',
            'department_id' => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $response = $this->post('/register', [
            'id_number' => 20990001,
            'name' => 'Test User',
            'phone_number' => '081234567890',
            'study_program_id' => 101,
            'email' => 'test@example.com',
            'password' => 'password',
            'password_confirmation' => 'password',
        ]);

        $this->assertAuthenticated('web');
        $response->assertRedirect(route('dashboard', absolute: false));
        $this->assertDatabaseHas('users', [
            'id_number' => 20990001,
            'role' => 'student',
        ]);
        $this->assertDatabaseHas('students', [
            'id_number' => 20990001,
            'study_program_id' => 101,
            'status' => 'active',
        ]);
    }
}
