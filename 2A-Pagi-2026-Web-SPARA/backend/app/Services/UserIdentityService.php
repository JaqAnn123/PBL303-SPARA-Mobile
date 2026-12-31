<?php

namespace App\Services;

class UserIdentityService
{
    public function isValidIdNumber(string $idNumber): bool
    {
        return (bool) preg_match('/^\d{6,20}$/', trim($idNumber));
    }

    public function normalizePhoneNumber(?string $phone): ?string
    {
        if ($phone === null || trim($phone) === '') {
            return null;
        }

        $digits = preg_replace('/[^0-9]/', '', $phone);
        if ($digits === '' || strlen($digits) < 10 || strlen($digits) > 15) {
            return null;
        }

        if (str_starts_with($digits, '0')) {
            return '62' . substr($digits, 1);
        }

        if (str_starts_with($digits, '62')) {
            return $digits;
        }

        return null;
    }

    public function extractValidEmails(array $emails): array
    {
        return array_values(array_filter(
            $emails,
            fn (mixed $email): bool => is_string($email) && filter_var(trim($email), FILTER_VALIDATE_EMAIL) !== false
        ));
    }
}
