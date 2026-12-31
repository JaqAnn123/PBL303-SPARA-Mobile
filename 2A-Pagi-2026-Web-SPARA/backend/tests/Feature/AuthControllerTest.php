<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthControllerTest extends TestCase
{
    use RefreshDatabase;

    private function seedStudyProgram(): int
    {
        DB::table('departments')->insert([
            'department_id'   => 1,
            'department_name' => 'Teknik Informatika',
            'created_at'      => now(),
            'updated_at'      => now(),
        ]);

        DB::table('study_programs')->insert([
            'study_program_id'   => 1,
            'study_program_name' => 'D3 Teknik Informatika',
            'department_id'      => 1,
            'created_at'         => now(),
            'updated_at'         => now(),
        ]);

        return 1;
    }

    public function test_dapat_registrasi_mahasiswa_baru(): void
    {
        $programId = $this->seedStudyProgram();

        $response = $this->postJson('/api/register', [
            'id_number'             => '2021101099',
            'name'                  => 'Mahasiswa Baru',
            'email'                 => 'mahasiswa.baru@example.com',
            'phone_number'          => '081234567899',
            'study_program_id'      => $programId,
            'password'              => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $response->assertCreated()
            ->assertJson(['message' => 'Register successful']);

        $this->assertDatabaseHas('users', [
            'id_number' => '2021101099',
            'email'     => 'mahasiswa.baru@example.com',
            'role'      => 'student',
        ]);
    }

    public function test_dapat_login_dan_mengambil_profil_me(): void
    {
        $user = User::create([
            'id_number'    => 2021101088,
            'name'         => 'User Aktif',
            'email'        => 'user.aktif@example.com',
            'phone_number' => '081234567888',
            'password'     => Hash::make('password123'),
            'role'         => 'student',
        ]);

        $loginResponse = $this->postJson('/api/login', [
            'id_number' => $user->id_number,
            'password'  => 'password123',
        ]);

        $loginResponse->assertOk()
            ->assertJson(['message' => 'Login successful']);

        $token = $loginResponse->json('access_token');
        $this->assertNotNull($token);

        $this->withToken($token)
            ->getJson('/api/me')
            ->assertOk()
            ->assertJson([
                'user' => [
                    'email' => 'user.aktif@example.com',
                ],
            ]);
    }

    public function test_validasi_registrasi_gagal_jika_data_tidak_valid(): void
    {
        $response = $this->postJson('/api/register', [
            'id_number' => '',
            'email'     => 'bukan-email',
            'password'  => '123',
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['id_number', 'email', 'password']);
    }

    public function test_return_401_jika_mengakses_me_tanpa_login(): void
    {
        $this->getJson('/api/me')->assertStatus(401);
    }
}
