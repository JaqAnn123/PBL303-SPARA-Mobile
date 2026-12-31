<?php

namespace App\Services;

class LoanScheduleService
{
    public function isValidTimeRange(string $startTime, string $endTime): bool
    {
        if (! preg_match('/^\d{2}:\d{2}$/', $startTime) || ! preg_match('/^\d{2}:\d{2}$/', $endTime)) {
            return false;
        }

        return strtotime($startTime) < strtotime($endTime);
    }

    public function durationInMinutes(string $startTime, string $endTime): ?int
    {
        if (! $this->isValidTimeRange($startTime, $endTime)) {
            return null;
        }

        return (int) ((strtotime($endTime) - strtotime($startTime)) / 60);
    }

    public function hasScheduleOverlap(string $startA, string $endA, string $startB, string $endB): bool
    {
        if (! $this->isValidTimeRange($startA, $endA) || ! $this->isValidTimeRange($startB, $endB)) {
            return false;
        }

        return strtotime($startA) < strtotime($endB) && strtotime($endA) > strtotime($startB);
    }

    public function filterActiveSchedules(array $schedules): array
    {
        return array_values(array_filter(
            $schedules,
            fn (array $item): bool => ! in_array($item['approval_status'] ?? '', ['rejected', 'cancelled'], true)
        ));
    }
}
