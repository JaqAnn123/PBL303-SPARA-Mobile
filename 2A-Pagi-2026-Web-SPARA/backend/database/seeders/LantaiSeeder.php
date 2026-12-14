<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class LantaiSeeder extends Seeder
{
    public function run(): void
    {
        $floors = [
            ['floor_number' => 1, 'floor_name' => 'Lantai 1'],
            ['floor_number' => 2, 'floor_name' => 'Lantai 2'],
            ['floor_number' => 3, 'floor_name' => 'Lantai 3'],
            ['floor_number' => 4, 'floor_name' => 'Lantai 4'],
            ['floor_number' => 5, 'floor_name' => 'Lantai 5'],
            ['floor_number' => 6, 'floor_name' => 'Lantai 6'],
            ['floor_number' => 7, 'floor_name' => 'Lantai 7'],
            ['floor_number' => 8, 'floor_name' => 'Lantai 8'],
            ['floor_number' => 9, 'floor_name' => 'Lantai 9'],
            ['floor_number' => 10, 'floor_name' => 'Lantai 10'],
            ['floor_number' => 11, 'floor_name' => 'Lantai 11'],
            ['floor_number' => 12, 'floor_name' => 'Lantai 12'],
        ];

        foreach ($floors as $floor) {
            DB::table('floors')->updateOrInsert(
                ['floor_number' => $floor['floor_number']],
                ['floor_name' => $floor['floor_name'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
