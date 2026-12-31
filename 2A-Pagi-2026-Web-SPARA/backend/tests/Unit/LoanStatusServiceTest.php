<?php

namespace Tests\Unit;

use App\Services\LoanStatusService;
use PHPUnit\Framework\TestCase;

class LoanStatusServiceTest extends TestCase
{
    protected LoanStatusService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new LoanStatusService();
    }

    public function test_peminjaman_pending_atau_approved_pic_dapat_dibatalkan(): void
    {
        $this->assertTrue($this->service->canBeCancelled('pending'));
        $this->assertTrue($this->service->canBeCancelled('approved_pic'));
    }

    public function test_peminjaman_sudah_disetujui_atau_ditolak_tidak_dapat_dibatalkan(): void
    {
        $this->assertFalse($this->service->canBeCancelled('approved'));
        $this->assertFalse($this->service->canBeCancelled('rejected'));
    }

    public function test_resolusi_status_akhir_dari_pic_dan_kepala(): void
    {
        $this->assertEquals('approved', $this->service->resolveOverallStatus('approved', 'approved'));
        $this->assertEquals('approved_pic', $this->service->resolveOverallStatus('approved', 'pending'));
        $this->assertEquals('rejected', $this->service->resolveOverallStatus('rejected', 'pending'));
        $this->assertNotNull($this->service->resolveOverallStatus('pending', 'pending'));
    }

    public function test_resolusi_status_null_jika_input_tidak_dikenali(): void
    {
        $this->assertNull($this->service->resolveOverallStatus('unknown', 'pending'));
    }

    public function test_filter_daftar_peminjaman_pending(): void
    {
        $loans = [
            ['loan_id' => 1, 'approval_status' => 'pending'],
            ['loan_id' => 2, 'approval_status' => 'approved'],
            ['loan_id' => 3, 'approval_status' => 'pending'],
        ];

        $pending = $this->service->filterPendingLoans($loans);

        $this->assertCount(2, $pending);
    }
}
