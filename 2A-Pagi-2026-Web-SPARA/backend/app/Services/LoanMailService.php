<?php

namespace App\Services;

use App\Mail\PeminjamanSelesaiMail;
use App\Models\Peminjaman;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

class LoanMailService
{
    public function sendApproved(Peminjaman $loan): bool
    {
        $loan->loadMissing(['ruangan', 'alat', 'peminjam']);
        $borrower = $loan->peminjam;

        if (!$borrower || !$borrower->email) {
            Log::warning('Approved loan email skipped: borrower email is missing', [
                'loan_id' => $loan->loan_id,
                'borrower_id' => $loan->borrower_id,
            ]);
            return false;
        }

        $email = trim((string) $borrower->email);
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            Log::warning('Approved loan email skipped: invalid borrower email', [
                'loan_id' => $loan->loan_id,
                'borrower_id' => $loan->borrower_id,
                'email' => $email,
            ]);
            return false;
        }

        $itemName = $loan->ruangan?->room_name
            ?? $loan->alat?->equipment_name
            ?? 'Item';
        $frontendUrl = rtrim((string) config('app.frontend_url', config('app.url')), '/');

        try {
            Mail::to($email)->send(new PeminjamanSelesaiMail(
                namaPeminjam: $borrower->name,
                itemName: $itemName,
                link: $frontendUrl . '/riwayat',
            ));

            return true;
        } catch (\Throwable $e) {
            Log::warning('Failed to send approved loan email', [
                'loan_id' => $loan->loan_id,
                'to' => $email,
                'error' => $e->getMessage(),
            ]);
            return false;
        }
    }
}
