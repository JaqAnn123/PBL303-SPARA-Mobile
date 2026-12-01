<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class RuanganSeeder extends Seeder
{
    public function run(): void
    {
        $rooms = [
            // === Building A ===
            ['room_code' => 'A-101', 'room_name' => 'Classroom A101',         'capacity' => 40,  'room_description' => 'Standard classroom on the 1st floor',           'room_status' => 'available',   'photo_path' => 'ruangan/a101.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'A-102', 'room_name' => 'Classroom A102',         'capacity' => 40,  'room_description' => 'Standard classroom on the 1st floor',           'room_status' => 'available',   'photo_path' => 'ruangan/a102.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'A-103', 'room_name' => 'Classroom A103',         'capacity' => 35,  'room_description' => 'Standard classroom on the 1st floor',           'room_status' => 'available',   'photo_path' => 'ruangan/a103.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'A-104', 'room_name' => 'Meeting Room A104',      'capacity' => 20,  'room_description' => 'Small meeting room on the 1st floor',           'room_status' => 'available',   'photo_path' => 'ruangan/a104.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'A-201', 'room_name' => 'Computer Lab A201',      'capacity' => 30,  'room_description' => 'Computer laboratory on the 2nd floor',          'room_status' => 'available',   'photo_path' => 'ruangan/a201.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'A-202', 'room_name' => 'Network Lab A202',       'capacity' => 25,  'room_description' => 'Computer network laboratory on the 2nd floor',  'room_status' => 'available',   'photo_path' => 'ruangan/a202.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'A-203', 'room_name' => 'Classroom A203',         'capacity' => 40,  'room_description' => 'Standard classroom on the 2nd floor',           'room_status' => 'maintenance', 'photo_path' => 'ruangan/a203.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'A-301', 'room_name' => 'Seminar Room A301',      'capacity' => 80,  'room_description' => 'Medium-capacity seminar room on the 3rd floor',  'room_status' => 'available',   'photo_path' => 'ruangan/a301.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 3],
            ['room_code' => 'A-302', 'room_name' => 'Lecturer Room A302',     'capacity' => 15,  'room_description' => 'Lecturer workroom on the 3rd floor',            'room_status' => 'available',   'photo_path' => 'ruangan/a302.jpg', 'building_id' => 1, 'pic_id_number' => 20230001, 'floor_number' => 3],
            // === Building B ===
            ['room_code' => 'B-101', 'room_name' => 'Classroom B101',         'capacity' => 45,  'room_description' => 'Large classroom on the 1st floor',              'room_status' => 'available',   'photo_path' => 'ruangan/b101.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'B-102', 'room_name' => 'Classroom B102',         'capacity' => 45,  'room_description' => 'Large classroom on the 1st floor',              'room_status' => 'available',   'photo_path' => 'ruangan/b102.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'B-103', 'room_name' => 'Library B103',           'capacity' => 60,  'room_description' => 'Faculty library on the 1st floor',              'room_status' => 'available',   'photo_path' => 'ruangan/b103.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'B-201', 'room_name' => 'Physics Lab B201',       'capacity' => 30,  'room_description' => 'Basic physics laboratory on the 2nd floor',     'room_status' => 'available',   'photo_path' => 'ruangan/b201.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'B-202', 'room_name' => 'Chemistry Lab B202',     'capacity' => 25,  'room_description' => 'Basic chemistry laboratory on the 2nd floor',   'room_status' => 'unavailable', 'photo_path' => 'ruangan/b202.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'B-203', 'room_name' => 'Classroom B203',         'capacity' => 40,  'room_description' => 'Standard classroom on the 2nd floor',           'room_status' => 'available',   'photo_path' => 'ruangan/b203.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'B-301', 'room_name' => 'Building B Hall',        'capacity' => 200, 'room_description' => 'Multipurpose hall on the 3rd floor',            'room_status' => 'available',   'photo_path' => 'ruangan/b301.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 3],
            ['room_code' => 'B-302', 'room_name' => 'Large Meeting Room B302','capacity' => 50,  'room_description' => 'Large meeting room on the 3rd floor',           'room_status' => 'available',   'photo_path' => 'ruangan/b302.jpg', 'building_id' => 2, 'pic_id_number' => 20230001, 'floor_number' => 3],
            // === Building C ===
            ['room_code' => 'C-101', 'room_name' => 'Classroom C101',              'capacity' => 40,  'room_description' => 'Standard classroom on the 1st floor',                         'room_status' => 'available',   'photo_path' => 'ruangan/c101.jpg', 'building_id' => 3, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'C-102', 'room_name' => 'Classroom C102',              'capacity' => 40,  'room_description' => 'Standard classroom on the 1st floor',                         'room_status' => 'maintenance', 'photo_path' => 'ruangan/c102.jpg', 'building_id' => 3, 'pic_id_number' => 20230001, 'floor_number' => 1],
            ['room_code' => 'C-201', 'room_name' => 'Multimedia Lab C201',         'capacity' => 30,  'room_description' => 'Multimedia laboratory on the 2nd floor',                      'room_status' => 'available',   'photo_path' => 'ruangan/c201.jpg', 'building_id' => 3, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'C-202', 'room_name' => 'Recording Studio C202',       'capacity' => 15,  'room_description' => 'Audio-visual recording studio on the 2nd floor',              'room_status' => 'available',   'photo_path' => 'ruangan/c202.jpg', 'building_id' => 3, 'pic_id_number' => 20230001, 'floor_number' => 2],
            ['room_code' => 'C-301', 'room_name' => 'Thesis Defense Room C301',    'capacity' => 30,  'room_description' => 'Thesis defense and examination room on the 3rd floor',        'room_status' => 'available',   'photo_path' => 'ruangan/c301.jpg', 'building_id' => 3, 'pic_id_number' => 20230001, 'floor_number' => 3],
        ];

        foreach ($rooms as $room) {
            DB::table('rooms')->updateOrInsert(
                ['room_code' => $room['room_code']],
                [
                    'room_name'        => $room['room_name'],
                    'capacity'         => $room['capacity'],
                    'room_description' => $room['room_description'],
                    'room_status'      => $room['room_status'],
                    'photo_path'       => $room['photo_path'],
                    'building_id'      => $room['building_id'],
                    'pic_id_number'    => $room['pic_id_number'],
                    'floor_number'     => $room['floor_number'],
                    'created_at'       => now(),
                    'updated_at'       => now(),
                ]
            );
        }
    }
}
