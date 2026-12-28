<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AlatSeeder extends Seeder
{
    public function run(): void
    {
        $equipment = [
            ['equipment_code' => 'ALT-001', 'equipment_name' => 'Epson EB-X41 Projector',    'equipment_description' => 'Portable projector for presentations',  'equipment_status' => 'available',    'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-002', 'equipment_name' => 'Lenovo ThinkPad Laptop',     'equipment_description' => 'Laptop for presentation purposes',       'equipment_status' => 'available',    'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-003', 'equipment_name' => 'Wireless Microphone',        'equipment_description' => 'Wireless microphone for events',         'equipment_status' => 'maintenance',  'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-004', 'equipment_name' => 'Canon EOS DSLR Camera',      'equipment_description' => 'Camera for event documentation',         'equipment_status' => 'available',    'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-005', 'equipment_name' => 'JBL Portable Speaker',       'equipment_description' => 'Speaker for seminar events',             'equipment_status' => 'available',    'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-006', 'equipment_name' => 'Camera Tripod',              'equipment_description' => 'Tripod for documentation',               'equipment_status' => 'maintenance',  'pic_id_number' => 20230001],
            ['equipment_code' => 'ALT-007', 'equipment_name' => 'Epson Scanner',              'equipment_description' => 'Office scanner for documents',           'equipment_status' => 'available',    'pic_id_number' => 20230001],
        ];

        foreach ($equipment as $item) {
            $payload = [
                'equipment_name'        => $item['equipment_name'],
                'equipment_description' => $item['equipment_description'],
                'equipment_status'      => $item['equipment_status'],
                'pic_id_number'         => $item['pic_id_number'],
                'updated_at'            => now(),
            ];

            $exists = DB::table('equipment')
                ->where('equipment_code', $item['equipment_code'])
                ->exists();

            if ($exists) {
                DB::table('equipment')
                    ->where('equipment_code', $item['equipment_code'])
                    ->update($payload);
            } else {
                DB::table('equipment')->insert(array_merge($payload, [
                    'equipment_code' => $item['equipment_code'],
                    'photo_path'     => null,
                    'created_at'     => now(),
                ]));
            }
        }
    }
}
