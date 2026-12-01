<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class FasilitasSeeder extends Seeder
{
    public function run(): void
    {
        // Facilities per room_code (English names matching SQL dump)
        $facilitiesData = [
            'A-101' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'WiFi'],
            'A-102' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'WiFi'],
            'A-103' => ['AC', 'Whiteboard', 'Desks and Chairs', 'Fan'],
            'A-104' => ['AC', 'Projector', 'Meeting Table', 'Meeting Chairs', 'WiFi', 'Whiteboard'],
            'A-201' => ['AC', 'Computer', 'Projector', 'Whiteboard', 'WiFi', 'Printer'],
            'A-202' => ['AC', 'Computer', 'Router', 'Switch', 'LAN Cable', 'WiFi', 'Projector'],
            'A-203' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs'],
            'A-301' => ['AC', 'Projector', 'Sound System', 'Podium', 'Desks and Chairs', 'WiFi', 'Microphone'],
            'A-302' => ['AC', 'Computer', 'Work Desk', 'Lockers', 'WiFi'],
            'B-101' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'WiFi'],
            'B-102' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'Fan'],
            'B-103' => ['AC', 'Bookshelf', 'Reading Table', 'Chair', 'Catalog Computer', 'WiFi'],
            'B-201' => ['AC', 'Physics Lab Equipment', 'Lab Table', 'Projector', 'WiFi', 'Whiteboard'],
            'B-202' => ['AC', 'Chemistry Lab Equipment', 'Lab Table', 'Materials Cabinet', 'Exhaust Fan'],
            'B-203' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'WiFi'],
            'B-301' => ['AC', 'Sound System', 'Podium', 'Stage', 'Folding Chairs', 'Large Projector', 'Microphone', 'WiFi'],
            'B-302' => ['AC', 'Projector', 'Meeting Table', 'Meeting Chairs', 'WiFi', 'Whiteboard', 'LED TV'],
            'C-101' => ['AC', 'Projector', 'Whiteboard', 'Desks and Chairs', 'WiFi'],
            'C-102' => ['AC', 'Whiteboard', 'Desks and Chairs'],
            'C-201' => ['AC', 'Computer', 'Camera', 'Green Screen', 'Projector', 'WiFi', 'Sound System'],
            'C-202' => ['AC', 'Audio Mixer', 'Microphone', 'Headphone', 'Soundproof', 'Recording Computer'],
            'C-301' => ['AC', 'Projector', 'Defense Table', 'Chair', 'WiFi', 'Microphone', 'Whiteboard'],
        ];

        foreach ($facilitiesData as $roomCode => $facilities) {
            $room = DB::table('rooms')->where('room_code', $roomCode)->first();

            if (!$room) {
                continue;
            }

            // Delete existing facilities (idempotent)
            DB::table('facilities')->where('room_id', $room->room_id)->delete();

            foreach ($facilities as $facilityName) {
                DB::table('facilities')->insert([
                    'facility_name' => $facilityName,
                    'room_id'       => $room->room_id,
                    'created_at'    => now(),
                    'updated_at'    => now(),
                ]);
            }
        }
    }
}
