<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class GedungSeeder extends Seeder
{
    public function run(): void
    {
        $buildings = [
            ['building_id' => 1, 'building_name' => 'Building A'],
            ['building_id' => 2, 'building_name' => 'Building B'],
            ['building_id' => 3, 'building_name' => 'Building C'],
            ['building_id' => 4, 'building_name' => 'Building D'],
            ['building_id' => 5, 'building_name' => 'Building E'],
        ];

        foreach ($buildings as $building) {
            DB::table('buildings')->updateOrInsert(
                ['building_id' => $building['building_id']],
                ['building_name' => $building['building_name'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
