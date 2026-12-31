<?php

namespace Tests\Unit;

use App\Services\EquipmentAvailabilityService;
use PHPUnit\Framework\TestCase;

class EquipmentAvailabilityServiceTest extends TestCase
{
    protected EquipmentAvailabilityService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new EquipmentAvailabilityService();
    }

    public function test_alat_tersedia_tanpa_bentrok_mengembalikan_true(): void
    {
        $this->assertTrue($this->service->isAvailableForLoan('available', false));
    }

    public function test_alat_maintenance_atau_bentrok_mengembalikan_false(): void
    {
        $this->assertFalse($this->service->isAvailableForLoan('maintenance', false));
        $this->assertFalse($this->service->isAvailableForLoan('available', true));
    }

    public function test_menemukan_tanggal_bentrok_pertama(): void
    {
        $requested = ['2026-07-01', '2026-07-02', '2026-07-03'];
        $booked = ['2026-07-02', '2026-07-05'];

        $conflict = $this->service->findFirstConflictDate($requested, $booked);

        $this->assertNotNull($conflict);
        $this->assertEquals('2026-07-02', $conflict);
    }

    public function test_tanggal_bentrok_null_jika_semua_tanggal_kosong(): void
    {
        $conflict = $this->service->findFirstConflictDate(['2026-07-10'], ['2026-07-11']);

        $this->assertNull($conflict);
    }

    public function test_filter_peralatan_dalam_maintenance(): void
    {
        $items = [
            ['equipment_name' => 'Proyektor', 'equipment_status' => 'available'],
            ['equipment_name' => 'Kamera DSLR', 'equipment_status' => 'maintenance'],
            ['equipment_name' => 'Mikrofon', 'equipment_status' => 'maintenance'],
        ];

        $maintenance = $this->service->filterMaintenanceEquipment($items);

        $this->assertCount(2, $maintenance);
    }
}
