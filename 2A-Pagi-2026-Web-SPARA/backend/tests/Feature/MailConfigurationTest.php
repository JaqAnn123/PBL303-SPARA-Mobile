<?php

namespace Tests\Feature;

use Tests\TestCase;

class MailConfigurationTest extends TestCase
{
    public function test_testing_uses_in_memory_mailer(): void
    {
        $this->assertSame('array', config('mail.default'));
        $this->assertSame('array', config('mail.mailers.array.transport'));
    }
}
