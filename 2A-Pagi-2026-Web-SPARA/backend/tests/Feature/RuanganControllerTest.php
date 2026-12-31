<?php

namespace Tests\Feature;

use App\Models\Ruangan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class RuanganControllerTest extends TestCase
{
    use RefreshDatabase;

    private function seedMasterData(): array
    {
        DB::table('buildings')->insert([
            'building_id'   => 1,
            'building_name' => 'Gedung Utama',
            'created_at'    => now(),
            'updated_at'    => now(),
        ]);

        DB::table('floors')->insert([
            'floor_number' => 1,
            'floor_name'   => 'Lantai 1',
            'created_at'   => now(),
            'updated_at'   => now(),
        ]);

        $admin = User::create([
            'id_number'    => 10000001,
            'name'         => 'Admin SPARA',
            'email'        => 'admin.spara@example.com',
            'phone_number' => '081234567890',
            'password'     => Hash::make('password'),
            'role'         => 'admin',
        ]);

        $pic = User::create([
            'id_number'    => 19880002,
            'name'         => 'PIC Lab',
            'email'        => 'pic.lab@example.com',
            'phone_number' => '081234567891',
            'password'     => Hash::make('password'),
            'role'         => 'pic',
        ]);

        return [$admin, $pic];
    }

    private function loginAsAdmin(User $admin): string
    {
        return auth('api')->login($admin);
    }

    private function createRuangan(User $pic, array $overrides = []): Ruangan
    {
        return Ruangan::create(array_merge([
            'room_code'        => 'R-' . uniqid(),
            'room_name'        => 'Ruang Teori',
            'capacity'         => 35,
            'room_description' => 'Ruang teori standar',
            'room_status'      => 'available',
            'floor_number'     => 1,
            'building_id'      => 1,
            'pic_id_number'    => $pic->id_number,
            'photo_path'       => 'ruangan/default.jpg',
        ], $overrides));
    }

    public function test_dapat_mengambil_semua_ruangan(): void
    {
        [$admin, $pic] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $this->createRuangan($pic, ['room_code' => 'R-101']);
        $this->createRuangan($pic, ['room_code' => 'R-102']);
        $this->createRuangan($pic, ['room_code' => 'R-103']);

        $response = $this->withToken($token)->getJson('/api/get-ruangan');

        $response->assertStatus(200)
            ->assertJsonCount(3, 'data');
    }

    public function test_dapat_mengambil_ruangan_by_id(): void
    {
        [$admin, $pic] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $ruangan = $this->createRuangan($pic, [
            'room_code' => 'R-301',
            'room_name' => 'Ruang Rapat',
        ]);

        $response = $this->withToken($token)->getJson("/api/ruangan/{$ruangan->room_id}");

        $response->assertOk()
            ->assertJson([
                'data' => [
                    'kode_ruangan' => 'R-301',
                    'name_ruangan' => 'Ruang Rapat',
                ],
            ]);
    }

    public function test_dapat_membuat_ruangan_baru(): void
    {
        [$admin, $pic] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $payload = [
            'room_code'        => 'R-305',
            'room_name'        => 'Ruang Multimedia',
            'capacity'         => 50,
            'facilities'       => 'Proyektor, AC, Papan Tulis',
            'room_description' => 'Ruang multimedia lantai 1',
            'room_status'      => 'available',
            'floor_number'     => 1,
            'building_id'      => 1,
            'pic_id_number'    => $pic->id_number,
        ];

        $response = $this->withToken($token)->postJson('/api/ruangan', $payload);

        $response->assertCreated()
            ->assertJson([
                'message' => 'Room added successfully',
                'data'    => [
                    'kode_ruangan' => 'R-305',
                    'name_ruangan' => 'Ruang Multimedia',
                ],
            ]);

        $this->assertDatabaseHas('rooms', [
            'room_code' => 'R-305',
            'room_name' => 'Ruang Multimedia',
        ]);
    }

    public function test_dapat_update_ruangan(): void
    {
        [$admin, $pic] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $ruangan = $this->createRuangan($pic, [
            'room_code' => 'R-401',
            'room_name' => 'Ruang Lama',
        ]);

        $response = $this->withToken($token)->putJson("/api/ruangan/{$ruangan->room_id}", [
            'room_code'        => 'R-401',
            'room_name'        => 'Ruang Seminar Baru',
            'capacity'         => 60,
            'facilities'       => 'Proyektor, Sound System',
            'room_description' => 'Diperbarui',
            'room_status'      => 'available',
            'floor_number'     => 1,
            'building_id'      => 1,
            'pic_id_number'    => $pic->id_number,
        ]);

        $response->assertOk()
            ->assertJson([
                'message' => 'Room updated successfully',
                'data'    => [
                    'name_ruangan' => 'Ruang Seminar Baru',
                ],
            ]);

        $this->assertDatabaseHas('rooms', [
            'room_id'   => $ruangan->room_id,
            'room_name' => 'Ruang Seminar Baru',
        ]);
    }

    public function test_dapat_delete_ruangan(): void
    {
        [$admin, $pic] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $ruangan = $this->createRuangan($pic, ['room_code' => 'R-501']);

        $response = $this->withToken($token)->deleteJson("/api/ruangan/{$ruangan->room_id}");

        $response->assertOk()
            ->assertJson(['message' => 'Room deleted successfully']);

        $this->assertDatabaseMissing('rooms', ['room_id' => $ruangan->room_id]);
    }

    public function test_validasi_gagal_jika_data_tidak_valid(): void
    {
        [$admin] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $response = $this->withToken($token)->postJson('/api/ruangan', [
            'room_code' => '',
            'room_name' => '',
            'capacity'  => 0,
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['room_code', 'room_name', 'capacity']);
    }

    public function test_return_404_jika_ruangan_tidak_ditemukan(): void
    {
        [$admin] = $this->seedMasterData();
        $token = $this->loginAsAdmin($admin);

        $this->withToken($token)
            ->getJson('/api/ruangan/99999')
            ->assertNotFound();
    }

    public function test_return_401_jika_belum_login(): void
    {
        $this->getJson('/api/get-ruangan')->assertStatus(401);
    }
}
