<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class PegawaiSbumSeeder extends Seeder
{
    public function run(): void
    {
        $employees = [
            ['id_number' => 10000002, 'role' => 'chair'],
            ['id_number' => 10000003, 'role' => 'admin'],
        ];

        foreach ($employees as $data) {
            DB::table('sbum_employees')->updateOrInsert(
                ['id_number' => $data['id_number']],
                ['role' => $data['role'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
