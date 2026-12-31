<?php

namespace Tests\Unit;

use App\Services\RoomCapacityService;
use PHPUnit\Framework\TestCase;

class RoomCapacityServiceTest extends TestCase
{
    protected RoomCapacityService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new RoomCapacityService();
    }

    public function test_kapasitas_mencukupi_mengembalikan_true(): void
    {
        $result = $this->service->isCapacitySufficient(40, 25);

        $this->assertTrue($result);
    }

    public function test_kapasitas_kurang_mengembalikan_false(): void
    {
        $result = $this->service->isCapacitySufficient(20, 35);

        $this->assertFalse($result);
    }

    public function test_jumlah_peserta_nol_atau_negatif_ditolak(): void
    {
        $this->assertFalse($this->service->isCapacitySufficient(40, 0));
        $this->assertFalse($this->service->isCapacitySufficient(40, -5));
    }

    public function test_sisa_kursi_dihitung_benar(): void
    {
        $remaining = $this->service->remainingSeats(40, 25);

        $this->assertNotNull($remaining);
        $this->assertEquals(15, $remaining);
    }

    public function test_sisa_kursi_null_jika_kapasitas_tidak_mencukupi(): void
    {
        $remaining = $this->service->remainingSeats(15, 30);

        $this->assertNull($remaining);
    }

    public function test_filter_ruangan_sesuai_kapasitas_dan_status_available(): void
    {
        $rooms = [
            ['room_name' => 'R.301', 'capacity' => 50, 'room_status' => 'available'],
            ['room_name' => 'R.302', 'capacity' => 60, 'room_status' => 'maintenance'],
            ['room_name' => 'R.303', 'capacity' => 20, 'room_status' => 'available'],
            ['room_name' => 'R.304', 'capacity' => 40, 'room_status' => 'available'],
        ];

        $suitable = $this->service->filterSuitableRooms($rooms, 30);

        $this->assertCount(2, $suitable);
        $this->assertEquals('R.301', $suitable[0]['room_name']);
    }
}
