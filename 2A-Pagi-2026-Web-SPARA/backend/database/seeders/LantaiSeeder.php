<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class LantaiSeeder extends Seeder
{
    public function run(): void
    {
        $floors = [
            ['floor_number' => 1, 'floor_name' => 'Floor 1'],
            ['floor_number' => 2, 'floor_name' => 'Floor 2'],
            ['floor_number' => 3, 'floor_name' => 'Floor 3'],
            ['floor_number' => 4, 'floor_name' => 'Floor 4'],
            ['floor_number' => 5, 'floor_name' => 'Floor 5'],
            ['floor_number' => 6, 'floor_name' => 'Floor 6'],
        ];

        foreach ($floors as $floor) {
            DB::table('floors')->updateOrInsert(
                ['floor_number' => $floor['floor_number']],
                ['floor_name' => $floor['floor_name'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
