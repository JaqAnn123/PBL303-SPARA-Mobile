<?php

namespace Tests\Unit;

use App\Services\UserIdentityService;
use PHPUnit\Framework\TestCase;

class UserIdentityServiceTest extends TestCase
{
    protected UserIdentityService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new UserIdentityService();
    }

    public function test_nomor_induk_valid_mengembalikan_true(): void
    {
        $this->assertTrue($this->service->isValidIdNumber('2021101001'));
    }

    public function test_nomor_induk_terlalu_pendek_atau_bukan_angka_mengembalikan_false(): void
    {
        $this->assertFalse($this->service->isValidIdNumber('123'));
        $this->assertFalse($this->service->isValidIdNumber('NIM202110'));
    }

    public function test_normalisasi_nomor_telepon_berhasil(): void
    {
        $normalized = $this->service->normalizePhoneNumber('0812-3456-7890');

        $this->assertNotNull($normalized);
        $this->assertEquals('6281234567890', $normalized);
    }

    public function test_normalisasi_nomor_telepon_kosong_atau_tidak_valid_mengembalikan_null(): void
    {
        $this->assertNull($this->service->normalizePhoneNumber(''));
        $this->assertNull($this->service->normalizePhoneNumber(null));
        $this->assertNull($this->service->normalizePhoneNumber('12345'));
    }

    public function test_ekstrak_email_valid_dari_daftar(): void
    {
        $emails = [
            'mahasiswa@polibatam.ac.id',
            'bukan-email',
            'pic@polibatam.ac.id',
            '',
        ];

        $valid = $this->service->extractValidEmails($emails);

        $this->assertCount(2, $valid);
    }
}
