<?php

namespace Database\Seeders;

use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class PeminjamanSeeder extends Seeder
{
    public function run(): void
    {
        $users     = DB::table('users')->pluck('id_number')->toArray();
        $equipment = DB::table('equipment')->pluck('equipment_id')->toArray();
        $rooms     = DB::table('rooms')->pluck('room_id')->toArray();

        $activityTypes  = ['academic', 'non-academic'];
        $notesList = [
            'Basic programming practicum activity',
            'Career development seminar',
            'Student industry visit activity',
            'Equipment loan for practicum purposes',
            'Room needed for academic activities',
            'Student organization activity',
            'National department seminar',
            'Soft skills development workshop',
            'Student final project presentation',
            null,
        ];

        $today   = Carbon::today();
        $maxDate = $today->copy()->addDays(15);

        $data = [];

        foreach ($users as $idNumber) {
            $count = rand(2, 3);

            for ($j = 0; $j < $count; $j++) {
                $activityDate = Carbon::createFromTimestamp(rand($today->timestamp, $maxDate->timestamp))->toDateString();
                $startHour    = rand(7, 16);
                $startMin     = [0, 15, 30, 45][rand(0, 3)];
                $endHour      = min($startHour + rand(1, 3), 20);
                $startTime    = sprintf('%02d:%02d:00', $startHour, $startMin);
                $endTime      = sprintf('%02d:%02d:00', $endHour, $startMin);
                $statusList   = ['pending', 'approved', 'rejected'];
                $status       = $statusList[rand(0, 2)];
                $borrowRoom   = rand(0, 1) === 0;
                $roomId       = $borrowRoom && !empty($rooms) ? $rooms[array_rand($rooms)] : null;
                $equipmentId  = !$borrowRoom && !empty($equipment) ? $equipment[array_rand($equipment)] : null;
                $now          = Carbon::now();

                $data[] = [
                    'activity_name'   => $activityTypes[array_rand($activityTypes)] . ' ' . strtoupper(substr(md5(uniqid()), 0, 4)),
                    'activity_type'   => $activityTypes[array_rand($activityTypes)],
                    'activity_date'   => $activityDate,
                    'start_date'      => null,
                    'end_date'        => null,
                    'start_time'      => $startTime,
                    'end_time'        => $endTime,
                    'notes'           => $notesList[array_rand($notesList)],
                    'head_reason'     => null,
                    'approval_status' => $status,
                    'borrower_id'     => $idNumber,
                    'equipment_id'    => $equipmentId,
                    'room_id'         => $roomId,
                    'created_on'      => $now,
                    'modified_on'     => $status !== 'pending' ? $now->copy()->addMinutes(rand(5, 120)) : null,
                    'created_at'      => $now,
                    'updated_at'      => $now,
                ];
            }
        }

        DB::table('loans')->insert($data);
    }
}
