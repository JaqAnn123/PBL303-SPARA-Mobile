<?php

namespace App\Services;

class RoomCapacityService
{
    public function isCapacitySufficient(int $capacity, int $participants): bool
    {
        if ($capacity <= 0 || $participants <= 0) {
            return false;
        }

        return $capacity >= $participants;
    }

    public function remainingSeats(int $capacity, int $participants): ?int
    {
        if (! $this->isCapacitySufficient($capacity, $participants)) {
            return null;
        }

        return $capacity - $participants;
    }

    public function filterSuitableRooms(array $rooms, int $minCapacity): array
    {
        if ($minCapacity <= 0) {
            return [];
        }

        return array_values(array_filter(
            $rooms,
            fn (array $room): bool =>
                ($room['room_status'] ?? '') === 'available'
                && ($room['capacity'] ?? 0) >= $minCapacity
        ));
    }
}
