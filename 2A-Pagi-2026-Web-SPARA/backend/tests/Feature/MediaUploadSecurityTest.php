<?php

namespace Tests\Feature;

use App\Models\Alat;
use App\Models\Ruangan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class MediaUploadSecurityTest extends TestCase
{
    use RefreshDatabase;

    private function fakePng(string $name = 'sample.png'): UploadedFile
    {
        $pngBytes = base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='
        );

        return UploadedFile::fake()->createWithContent($name, $pngBytes);
    }

    private function createUser(int $idNumber, string $role): User
    {
        return User::create([
            'id_number'    => $idNumber,
            'name'         => ucfirst($role) . ' ' . $idNumber,
            'email'        => "{$role}{$idNumber}@example.com",
            'phone_number' => '081234567890',
            'password'     => Hash::make('password'),
            'role'         => $role,
        ]);
    }

    private function seedBuildingAndFloor(): void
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
    }

    public function test_admin_can_upload_update_remove_and_delete_room_photo_visible_to_all_roles(): void
    {
        Storage::fake('public');
        $this->seedBuildingAndFloor();

        $admin   = $this->createUser(1001, 'admin');
        $pic     = $this->createUser(1002, 'pic');
        $student = $this->createUser(1003, 'student');

        // 1. Admin creates room with Indonesian payload keys (matching KelolaRuangan.jsx) + photo.
        $createRes = $this->actingAs($admin, 'api')->post('/api/ruangan', [
            'kode_ruangan'      => 'GU-101',
            'name_ruangan'      => 'Ruang Rapat Utama',
            'kapasitas'         => 30,
            'fasilitas'         => 'AC, Proyektor',
            'deskripsi_ruangan' => 'Ruang rapat gedung utama',
            'status_ruangan'    => 'tersedia',
            'nomor_lantai'      => 1,
            'id_gedung'         => 1,
            'id_number_pic'     => $pic->id_number,
            'foto'              => $this->fakePng('ruang1.png'),
        ]);

        $createRes->assertCreated();
        $roomId = $createRes->json('data.id');
        $firstUrl = $createRes->json('data.path_foto');
        $this->assertNotNull($firstUrl);
        $this->assertStringContainsString('/storage/ruangan/', $firstUrl);

        $room = Ruangan::findOrFail($roomId);
        $firstPath = $room->photo_path;
        Storage::disk('public')->assertExists($firstPath);

        // 2. Borrower (mahasiswa) & PIC see the uploaded photo on /api/get-ruangan.
        foreach ([$student, $pic, $admin] as $viewer) {
            $listRes = $this->actingAs($viewer, 'api')->getJson('/api/get-ruangan');
            $listRes->assertOk();
            $this->assertSame($firstUrl, $listRes->json('data.0.path_foto'));
        }

        // 3. Admin replaces room photo via POST + _method=PUT; old file is deleted.
        $updateRes = $this->actingAs($admin, 'api')->post("/api/ruangan/{$roomId}", [
            '_method'           => 'PUT',
            'kode_ruangan'      => 'GU-101',
            'name_ruangan'      => 'Ruang Rapat Utama',
            'kapasitas'         => 35,
            'fasilitas'         => 'AC, Proyektor, WiFi',
            'deskripsi_ruangan' => 'Diperbarui',
            'status_ruangan'    => 'tersedia',
            'nomor_lantai'      => 1,
            'id_gedung'         => 1,
            'id_number_pic'     => $pic->id_number,
            'foto'              => $this->fakePng('ruang2.png'),
        ]);

        $updateRes->assertOk();
        $secondUrl = $updateRes->json('data.path_foto');
        $this->assertNotNull($secondUrl);
        $this->assertNotSame($firstUrl, $secondUrl);

        $room->refresh();
        $secondPath = $room->photo_path;
        Storage::disk('public')->assertMissing($firstPath);
        Storage::disk('public')->assertExists($secondPath);

        // 4. Admin removes room photo; disk file is deleted and path_foto becomes null.
        $removeRes = $this->actingAs($admin, 'api')->post("/api/ruangan/{$roomId}", [
            '_method'           => 'PUT',
            'kode_ruangan'      => 'GU-101',
            'name_ruangan'      => 'Ruang Rapat Utama',
            'kapasitas'         => 35,
            'fasilitas'         => 'AC, Proyektor, WiFi',
            'deskripsi_ruangan' => 'Tanpa foto',
            'status_ruangan'    => 'tersedia',
            'nomor_lantai'      => 1,
            'id_gedung'         => 1,
            'id_number_pic'     => $pic->id_number,
            'remove_foto'       => '1',
        ]);

        $removeRes->assertOk();
        $this->assertNull($removeRes->json('data.path_foto'));
        Storage::disk('public')->assertMissing($secondPath);

        // 5. Re-upload then delete room cleans up disk file.
        $this->actingAs($admin, 'api')->post("/api/ruangan/{$roomId}", [
            '_method'           => 'PUT',
            'kode_ruangan'      => 'GU-101',
            'name_ruangan'      => 'Ruang Rapat Utama',
            'kapasitas'         => 35,
            'fasilitas'         => 'AC',
            'status_ruangan'    => 'tersedia',
            'nomor_lantai'      => 1,
            'id_gedung'         => 1,
            'id_number_pic'     => $pic->id_number,
            'foto'              => $this->fakePng('ruang3.png'),
        ])->assertOk();

        $thirdPath = $room->fresh()->photo_path;
        Storage::disk('public')->assertExists($thirdPath);

        $this->actingAs($admin, 'api')->deleteJson("/api/ruangan/{$roomId}")->assertOk();
        Storage::disk('public')->assertMissing($thirdPath);
    }

    public function test_admin_can_upload_update_remove_and_delete_equipment_photo(): void
    {
        Storage::fake('public');

        $admin   = $this->createUser(2001, 'admin');
        $pic     = $this->createUser(2002, 'pic');
        $student = $this->createUser(2003, 'student');

        $createRes = $this->actingAs($admin, 'api')->post('/api/alat', [
            'equipment_code'        => 'ALT-001',
            'equipment_name'        => 'Proyektor Epson',
            'equipment_description' => 'Proyektor ruang kelas',
            'equipment_status'      => 'available',
            'pic_id_number'         => $pic->id_number,
            'foto'                  => $this->fakePng('alat1.png'),
        ]);

        $createRes->assertCreated();
        $alatId = $createRes->json('data.id');
        $firstUrl = $createRes->json('data.path_foto');
        $this->assertNotNull($firstUrl);
        $this->assertStringContainsString('/storage/alat/', $firstUrl);

        $alat = Alat::findOrFail($alatId);
        $firstPath = $alat->photo_path;
        Storage::disk('public')->assertExists($firstPath);

        // Borrower sees the uploaded equipment photo.
        $listRes = $this->actingAs($student, 'api')->getJson('/api/get-alat');
        $listRes->assertOk();
        $this->assertSame($firstUrl, $listRes->json('data.0.path_foto'));

        // Update equipment photo deletes old file.
        $updateRes = $this->actingAs($admin, 'api')->post("/api/alat/{$alatId}", [
            '_method'               => 'PUT',
            'equipment_code'        => 'ALT-001',
            'equipment_name'        => 'Proyektor Epson 4K',
            'equipment_description' => 'Diperbarui',
            'equipment_status'      => 'available',
            'pic_id_number'         => $pic->id_number,
            'foto'                  => $this->fakePng('alat2.png'),
        ]);
        $updateRes->assertOk();
        $secondPath = $alat->fresh()->photo_path;
        Storage::disk('public')->assertMissing($firstPath);
        Storage::disk('public')->assertExists($secondPath);

        // Remove equipment photo clears path_foto.
        $removeRes = $this->actingAs($admin, 'api')->post("/api/alat/{$alatId}", [
            '_method'          => 'PUT',
            'equipment_code'   => 'ALT-001',
            'equipment_name'   => 'Proyektor Epson 4K',
            'equipment_status' => 'available',
            'remove_foto'      => '1',
        ]);
        $removeRes->assertOk();
        $this->assertNull($removeRes->json('data.path_foto'));
        Storage::disk('public')->assertMissing($secondPath);

        // Re-upload and delete equipment removes file from disk.
        $this->actingAs($admin, 'api')->post("/api/alat/{$alatId}", [
            '_method'          => 'PUT',
            'equipment_code'   => 'ALT-001',
            'equipment_name'   => 'Proyektor Epson 4K',
            'equipment_status' => 'available',
            'foto'             => $this->fakePng('alat3.png'),
        ])->assertOk();
        $thirdPath = $alat->fresh()->photo_path;
        Storage::disk('public')->assertExists($thirdPath);

        $this->actingAs($admin, 'api')->deleteJson("/api/alat/{$alatId}")->assertOk();
        Storage::disk('public')->assertMissing($thirdPath);
    }

    public function test_pic_can_update_but_cannot_create_or_delete_equipment(): void
    {
        Storage::fake('public');
        $pic = $this->createUser(2004, 'pic');
        $alat = Alat::create([
            'equipment_code'        => 'ALT-PIC-001',
            'equipment_name'        => 'Peralatan PIC',
            'equipment_description' => 'Data awal',
            'equipment_status'      => 'available',
            'pic_id_number'         => $pic->id_number,
        ]);

        $this->actingAs($pic, 'api')->postJson('/api/alat', [
            'equipment_code'   => 'ALT-PIC-002',
            'equipment_name'   => 'Alat Baru',
            'equipment_status' => 'available',
        ])->assertForbidden();

        $this->actingAs($pic, 'api')->post("/api/alat/{$alat->equipment_id}", [
            '_method'               => 'PUT',
            'equipment_code'        => 'ALT-CHANGED-BY-PIC',
            'equipment_name'        => 'Nama Diubah PIC',
            'equipment_description' => 'Diperbarui oleh PIC',
            'equipment_status'      => 'maintenance',
            'pic_id_number'         => 9999,
            'foto'                  => $this->fakePng('pic-equipment.png'),
        ])->assertOk()
            ->assertJsonPath('data.equipment_name', 'Peralatan PIC')
            ->assertJsonPath('data.equipment_code', 'ALT-PIC-001')
            ->assertJsonPath('data.equipment_description', 'Diperbarui oleh PIC')
            ->assertJsonPath('data.equipment_status', 'maintenance');

        $alat->refresh();
        $this->assertSame($pic->id_number, $alat->pic_id_number);
        Storage::disk('public')->assertExists($alat->photo_path);

        $this->actingAs($pic, 'api')
            ->deleteJson("/api/alat/{$alat->equipment_id}")
            ->assertForbidden();
    }

    public function test_unauthorized_users_and_invalid_files_are_blocked(): void
    {
        Storage::fake('public');
        $this->seedBuildingAndFloor();

        $admin   = $this->createUser(3001, 'admin');
        $pic     = $this->createUser(3002, 'pic');
        $student = $this->createUser(3003, 'student');

        $room = Ruangan::create([
            'room_code'        => 'GU-201',
            'room_name'        => 'Ruang Kuliah',
            'capacity'         => 40,
            'room_description' => 'Kelas',
            'room_status'      => 'available',
            'photo_path'       => 'ruangan/default.jpg',
            'building_id'      => 1,
            'pic_id_number'    => $pic->id_number,
            'floor_number'     => 1,
        ]);

        // Missing placeholder file returns null instead of broken URL.
        $this->actingAs($student, 'api')
            ->getJson('/api/get-ruangan')
            ->assertOk()
            ->assertJsonPath('data.0.path_foto', null);

        // Mahasiswa cannot create/update/delete rooms or equipment.
        $this->actingAs($student, 'api')->postJson('/api/ruangan', [])->assertForbidden();
        $this->actingAs($student, 'api')->putJson("/api/ruangan/{$room->room_id}", [])->assertForbidden();
        $this->actingAs($student, 'api')->deleteJson("/api/ruangan/{$room->room_id}")->assertForbidden();
        $this->actingAs($student, 'api')->postJson('/api/alat', [])->assertForbidden();

        // PIC cannot create or delete rooms; only photo, description, and status are editable.
        $this->actingAs($pic, 'api')->postJson('/api/ruangan', [])->assertForbidden();
        $this->actingAs($pic, 'api')->deleteJson("/api/ruangan/{$room->room_id}")->assertForbidden();
        $this->actingAs($pic, 'api')->post("/api/ruangan/{$room->room_id}", [
            '_method'        => 'PUT',
            'kode_ruangan'   => 'GU-CHANGED',
            'name_ruangan'   => 'Nama Diubah PIC',
            'kapasitas'      => 999,
            'fasilitas'      => 'Diubah PIC',
            'deskripsi_ruangan' => 'Deskripsi diperbarui PIC',
            'status_ruangan' => 'maintenance',
            'nomor_lantai'   => 99,
            'id_gedung'      => 99,
            'id_number_pic'  => 9999,
            'foto'           => $this->fakePng('pic-room.png'),
        ], ['Accept' => 'application/json'])->assertOk()
            ->assertJsonPath('data.kode_ruangan', 'GU-201')
            ->assertJsonPath('data.name_ruangan', 'Ruang Kuliah')
            ->assertJsonPath('data.kapasitas', 40)
            ->assertJsonPath('data.deskripsi_ruangan', 'Deskripsi diperbarui PIC')
            ->assertJsonPath('data.status_ruangan', 'maintenance');

        $room->refresh();
        $this->assertSame('Deskripsi diperbarui PIC', $room->room_description);
        $this->assertSame($pic->id_number, $room->pic_id_number);
        $this->assertSame(1, $room->building_id);
        $this->assertSame(1, $room->floor_number);
        Storage::disk('public')->assertExists($room->photo_path);

        // Reject dangerous / non-image uploads (e.g. SVG or PHP disguised).
        $svgUpload = UploadedFile::fake()->createWithContent(
            'evil.svg',
            '<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>'
        );

        $this->actingAs($admin, 'api')->post('/api/alat', [
            'equipment_code'   => 'ALT-999',
            'equipment_name'   => 'Alat Uji',
            'equipment_status' => 'available',
            'foto'             => $svgUpload,
        ], ['Accept' => 'application/json'])->assertStatus(422);

        $this->actingAs($student, 'api')->post('/api/update-profile-photo', [
            'profile_picture' => $svgUpload,
        ], ['Accept' => 'application/json'])->assertStatus(422);
    }

    public function test_user_can_upload_and_display_profile_photo_securely(): void
    {
        Storage::fake('public');

        $student = $this->createUser(4001, 'student');

        $firstRes = $this->actingAs($student, 'api')->post('/api/update-profile-photo', [
            'profile_picture' => $this->fakePng('avatar1.png'),
        ], ['Accept' => 'application/json']);

        $firstRes->assertOk();
        $firstUrl = $firstRes->json('user.profile_picture');
        $this->assertNotNull($firstUrl);
        $this->assertStringContainsString('/storage/profile_picture/', $firstUrl);

        $firstPath = $student->fresh()->profile_picture;
        Storage::disk('public')->assertExists($firstPath);

        // /api/me returns the same valid URL.
        $meRes = $this->actingAs($student, 'api')->getJson('/api/me');
        $meRes->assertOk()->assertJsonPath('user.profile_picture', $firstUrl);

        // Uploading a new photo deletes the previous one from disk.
        $secondRes = $this->actingAs($student, 'api')->post('/api/update-profile-photo', [
            'profile_picture' => $this->fakePng('avatar2.png'),
        ], ['Accept' => 'application/json']);

        $secondRes->assertOk();
        $secondPath = $student->fresh()->profile_picture;
        Storage::disk('public')->assertMissing($firstPath);
        Storage::disk('public')->assertExists($secondPath);
    }
}
