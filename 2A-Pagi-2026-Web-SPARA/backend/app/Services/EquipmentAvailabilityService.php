<?php

namespace App\Services;

class EquipmentAvailabilityService
{
    public function isAvailableForLoan(string $status, bool $hasConflict): bool
    {
        if ($status !== 'available') {
            return false;
        }

        return ! $hasConflict;
    }

    public function findFirstConflictDate(array $requestedDates, array $bookedDates): ?string
    {
        foreach ($requestedDates as $date) {
            if (in_array($date, $bookedDates, true)) {
                return $date;
            }
        }

        return null;
    }

    public function filterMaintenanceEquipment(array $equipmentList): array
    {
        return array_values(array_filter(
            $equipmentList,
            fn (array $item): bool => ($item['equipment_status'] ?? '') === 'maintenance'
        ));
    }
}
