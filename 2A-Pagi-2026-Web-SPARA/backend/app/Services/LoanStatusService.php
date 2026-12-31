<?php

namespace App\Services;

class LoanStatusService
{
    public function canBeCancelled(string $approvalStatus): bool
    {
        return in_array($approvalStatus, ['pending', 'approved_pic'], true);
    }

    public function resolveOverallStatus(string $picStatus, string $headStatus): ?string
    {
        $validStatuses = ['pending', 'approved', 'rejected'];

        if (! in_array($picStatus, $validStatuses, true) || ! in_array($headStatus, $validStatuses, true)) {
            return null;
        }

        if ($picStatus === 'rejected' || $headStatus === 'rejected') {
            return 'rejected';
        }

        if ($picStatus === 'approved' && $headStatus === 'approved') {
            return 'approved';
        }

        if ($picStatus === 'approved' && $headStatus === 'pending') {
            return 'approved_pic';
        }

        return 'pending';
    }

    public function filterPendingLoans(array $loans): array
    {
        return array_values(array_filter(
            $loans,
            fn (array $loan): bool => ($loan['approval_status'] ?? '') === 'pending'
        ));
    }
}
