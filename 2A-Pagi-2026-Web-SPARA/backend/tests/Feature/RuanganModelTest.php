<?php

namespace Tests\Feature;

use App\Models\Ruangan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class RuanganModelTest extends TestCase
{
    use RefreshDatabase;

    private function seedPrerequisites(): User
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

        return User::create([
            'id_number'    => 19880001,
            'name'         => 'PIC Ruangan',
            'email'        => 'pic.ruangan@example.com',
            'phone_number' => '081234567890',
            'password'     => Hash::make('password'),
            'role'         => 'pic',
        ]);
    }

    private function createRuangan(User $pic, array $overrides = []): Ruangan
    {
        return Ruangan::create(array_merge([
            'room_code'        => 'R-' . uniqid(),
            'room_name'        => 'Ruang Kuliah',
            'capacity'         => 40,
            'room_description' => 'Ruang kuliah ber-AC',
            'room_status'      => 'available',
            'floor_number'     => 1,
            'building_id'      => 1,
            'pic_id_number'    => $pic->id_number,
            'photo_path'       => 'ruangan/default.jpg',
        ], $overrides));
    }

    public function test_dapat_membuat_ruangan_baru(): void
    {
        $pic = $this->seedPrerequisites();

        $ruangan = $this->createRuangan($pic, [
            'room_code' => 'R-101',
            'room_name' => 'Ruang Lab Komputer',
        ]);

        $this->assertDatabaseHas('rooms', [
            'room_code' => 'R-101',
            'room_name' => 'Ruang Lab Komputer',
        ]);
        $this->assertNotNull($ruangan->room_id);
    }

    public function test_dapat_mengambil_ruangan_berdasarkan_id(): void
    {
        $pic = $this->seedPrerequisites();
        $ruangan = $this->createRuangan($pic, ['room_name' => 'Ruang Seminar']);

        $found = Ruangan::find($ruangan->room_id);

        $this->assertNotNull($found);
        $this->assertEquals('Ruang Seminar', $found->room_name);
    }

    public function test_dapat_update_ruangan(): void
    {
        $pic = $this->seedPrerequisites();
        $ruangan = $this->createRuangan($pic, ['room_name' => 'Ruang Lama']);

        $ruangan->update(['room_name' => 'Ruang Baru']);

        $this->assertDatabaseHas('rooms', [
            'room_id'   => $ruangan->room_id,
            'room_name' => 'Ruang Baru',
        ]);
    }

    public function test_dapat_delete_ruangan(): void
    {
        $pic = $this->seedPrerequisites();
        $ruangan = $this->createRuangan($pic);
        $id = $ruangan->room_id;

        $ruangan->delete();

        $this->assertDatabaseMissing('rooms', ['room_id' => $id]);
    }

    public function test_jumlah_data_ruangan_sesuai(): void
    {
        $pic = $this->seedPrerequisites();
        $this->createRuangan($pic, ['room_code' => 'R-201']);
        $this->createRuangan($pic, ['room_code' => 'R-202']);
        $this->createRuangan($pic, ['room_code' => 'R-203']);

        $this->assertDatabaseCount('rooms', 3);
    }
}
