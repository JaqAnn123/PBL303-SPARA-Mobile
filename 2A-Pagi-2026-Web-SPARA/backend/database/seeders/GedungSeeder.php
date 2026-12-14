<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class GedungSeeder extends Seeder
{
    public function run(): void
    {
        $buildings = [
            ['building_id' => 1, 'building_name' => 'Gedung Utama/PES'],
            ['building_id' => 2, 'building_name' => 'Apartment'],
            ['building_id' => 3, 'building_name' => 'Teaching Factory (RTF)'],
            ['building_id' => 4, 'building_name' => 'Technopreneur'],
            ['building_id' => 5, 'building_name' => 'Tower A'],
            ['building_id' => 6, 'building_name' => 'Teknologi Rekayasa Industri (TRAIN)'],
        ];

        foreach ($buildings as $building) {
            DB::table('buildings')->updateOrInsert(
                ['building_id' => $building['building_id']],
                ['building_name' => $building['building_name'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
