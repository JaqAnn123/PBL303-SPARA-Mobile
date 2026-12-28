<?php

namespace Tests\Feature;

use App\Models\Peminjaman;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class KepalaRescheduleTest extends TestCase
{
    use RefreshDatabase;

    public function test_head_reschedule_marks_peminjaman_as_disetujui()
    {
        $user = User::create([
            'id_number' => 1001,
            'name' => 'Kepala Uji',
            'email' => 'kepala@example.com',
            'phone_number' => '081234567890',
            'password' => Hash::make('password'),
            'role' => 'head',
        ]);

        $peminjaman = Peminjaman::create([
            'activity_name' => 'Rapat Internal',
            'activity_type' => 'academic',
            'activity_date' => now()->addDay()->toDateString(),
            'start_date' => now()->addDay()->toDateString(),
            'end_date' => now()->addDay()->toDateString(),
            'start_time' => '08:00:00',
            'end_time' => '10:00:00',
            'approval_status' => 'pending',
            'borrower_id' => $user->id_number,
        ]);

        $response = $this->actingAs($user, 'api')
            ->postJson("/api/kepala/jadwalkan-ulang/{$peminjaman->loan_id}", [
                'activity_date_new' => now()->addDays(2)->toDateString(),
                'start_time_new' => '09:00',
                'end_time_new' => '11:00',
                'head_reason' => 'Perlu penyesuaian jadwal',
            ]);

        $response->assertOk();

        $peminjaman->refresh();

        $this->assertSame('approved', $peminjaman->approval_status);
        $this->assertSame(now()->addDays(2)->toDateString(), $peminjaman->activity_date->toDateString());
        $this->assertDatabaseHas('notifications', [
            'loan_id' => $peminjaman->loan_id,
            'type' => 'approved',
        ]);
    }
}