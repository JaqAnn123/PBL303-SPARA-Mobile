<?php

namespace Tests\Feature;

use App\Mail\PeminjamanSelesaiMail;
use App\Models\Peminjaman;
use App\Models\User;
use App\Services\LoanMailService;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class ApprovedLoanMailTest extends TestCase
{
    public function test_approved_loan_email_is_sent_to_borrower(): void
    {
        Mail::fake();

        $borrower = new User([
            'id_number' => 1001,
            'name' => 'Peminjam Uji',
            'email' => 'peminjam@example.com',
        ]);

        $loan = new Peminjaman([
            'loan_id' => 123,
            'borrower_id' => 1001,
        ]);
        $loan->setRelation('peminjam', $borrower);
        $loan->setRelation('ruangan', null);
        $loan->setRelation('alat', null);

        $sent = app(LoanMailService::class)->sendApproved($loan);

        $this->assertTrue($sent);
        Mail::assertSent(PeminjamanSelesaiMail::class, function ($mail) use ($borrower) {
            return $mail->hasTo($borrower->email)
                && $mail->namaPeminjam === $borrower->name
                && $mail->itemName === 'Item';
        });
    }

    public function test_approved_loan_email_is_not_sent_for_invalid_email(): void
    {
        Mail::fake();

        $borrower = new User([
            'id_number' => 1002,
            'name' => 'Peminjam Salah',
            'email' => 'bukan-email',
        ]);

        $loan = new Peminjaman([
            'loan_id' => 124,
            'borrower_id' => 1002,
        ]);
        $loan->setRelation('peminjam', $borrower);

        $sent = app(LoanMailService::class)->sendApproved($loan);

        $this->assertFalse($sent);
        Mail::assertNothingSent();
    }
}
