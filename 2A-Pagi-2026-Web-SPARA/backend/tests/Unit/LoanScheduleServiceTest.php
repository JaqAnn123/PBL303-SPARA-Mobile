<?php

namespace Tests\Unit;

use App\Services\LoanScheduleService;
use PHPUnit\Framework\TestCase;

class LoanScheduleServiceTest extends TestCase
{
    protected LoanScheduleService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new LoanScheduleService();
    }

    public function test_rentang_waktu_valid_mengembalikan_true(): void
    {
        $this->assertTrue($this->service->isValidTimeRange('08:00', '10:30'));
    }

    public function test_jam_selesai_lebih_awal_atau_sama_mengembalikan_false(): void
    {
        $this->assertFalse($this->service->isValidTimeRange('13:00', '11:00'));
        $this->assertFalse($this->service->isValidTimeRange('09:00', '09:00'));
    }

    public function test_durasi_peminjaman_dihitung_dalam_menit(): void
    {
        $duration = $this->service->durationInMinutes('08:00', '10:30');

        $this->assertNotNull($duration);
        $this->assertEquals(150, $duration);
    }

    public function test_durasi_null_jika_rentang_waktu_tidak_valid(): void
    {
        $this->assertNull($this->service->durationInMinutes('14:00', '12:00'));
        $this->assertNull($this->service->durationInMinutes('invalid', '12:00'));
    }

    public function test_deteksi_jadwal_bentrok_dan_tidak_bentrok(): void
    {
        $this->assertTrue($this->service->hasScheduleOverlap('08:00', '11:00', '10:00', '12:00'));
        $this->assertFalse($this->service->hasScheduleOverlap('08:00', '10:00', '10:00', '12:00'));
    }

    public function test_filter_jadwal_aktif_mengabaikan_rejected_dan_cancelled(): void
    {
        $schedules = [
            ['loan_id' => 1, 'approval_status' => 'pending'],
            ['loan_id' => 2, 'approval_status' => 'rejected'],
            ['loan_id' => 3, 'approval_status' => 'approved'],
            ['loan_id' => 4, 'approval_status' => 'cancelled'],
        ];

        $active = $this->service->filterActiveSchedules($schedules);

        $this->assertCount(2, $active);
    }
}
