<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class ApiRegistrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_registration_creates_a_student_with_a_valid_program(): void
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

        $this->postJson('/api/register', [
            'id_number' => 20990002,
            'name' => 'Mobile Test User',
            'email' => 'mobile-test@example.com',
            'phone_number' => '081234567890',
            'study_program_id' => 101,
            'password' => 'secret123',
            'password_confirmation' => 'secret123',
        ])->assertCreated();

        $this->assertDatabaseHas('users', [
            'id_number' => 20990002,
            'role' => 'student',
        ]);
        $this->assertDatabaseHas('students', [
            'id_number' => 20990002,
            'study_program_id' => 101,
            'status' => 'active',
        ]);
    }
}
