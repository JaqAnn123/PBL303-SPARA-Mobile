<?php

namespace App\Services;

use App\Models\Peminjaman;
use Illuminate\Support\Facades\DB;

class LoanReservation
{
    public function lockResources(?int $roomId, ?int $equipmentId): array
    {
        $room = $roomId
            ? DB::table('rooms')->where('room_id', $roomId)->lockForUpdate()->first()
            : null;

        if ($roomId && ! $room) {
            abort(404, 'Room not found.');
        }

        $equipment = $equipmentId
            ? DB::table('equipment')->where('equipment_id', $equipmentId)->lockForUpdate()->first()
            : null;

        if ($equipmentId && ! $equipment) {
            abort(404, 'Equipment not found.');
        }

        return ['room' => $room, 'equipment' => $equipment];
    }

    public function conflictingDate(
        string $resourceColumn,
        int $resourceId,
        array $dates,
        string $startTime,
        string $endTime,
        ?int $excludeLoanId = null,
    ): ?string {
        foreach ($dates as $date) {
            $query = Peminjaman::where($resourceColumn, $resourceId)
                ->whereNotIn('approval_status', ['rejected', 'cancelled'])
                ->where(function ($query) use ($date) {
                    $query->whereDate('activity_date',  $date)
                        ->orWhere(function ($query) use ($date) {
                            $query->whereDate('start_date', '<=', $date)
                                ->whereDate('end_date', '>=', $date);
                        });
                })
                ->where('start_time', '<', $endTime)
                ->where('end_time', '>', $startTime);

            if ($excludeLoanId !== null) {
                $query->where('loan_id', '!=', $excludeLoanId);
            }

            if ($query->exists()) {
                return $date;
            }
        }

        return null;
    }
}
