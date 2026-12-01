<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class mahasiswaSeeder extends Seeder
{
    public function run(): void
    {
        $students = [
            ['id_number' => 2021101001, 'class_name' => 'TI-3A', 'cohort_year' => '2021', 'status' => 'active', 'study_program_id' => 101],
            ['id_number' => 2021101002, 'class_name' => 'TI-3A', 'cohort_year' => '2021', 'status' => 'active', 'study_program_id' => 101],
            ['id_number' => 2021101003, 'class_name' => 'TI-3B', 'cohort_year' => '2021', 'status' => 'active', 'study_program_id' => 103],
            ['id_number' => 2021101004, 'class_name' => 'TI-3C', 'cohort_year' => '2021', 'status' => 'active', 'study_program_id' => 102],
            ['id_number' => 2022202001, 'class_name' => 'SI-2B', 'cohort_year' => '2022', 'status' => 'active', 'study_program_id' => 201],
            ['id_number' => 2022202002, 'class_name' => 'SI-2C', 'cohort_year' => '2022', 'status' => 'active', 'study_program_id' => 202],
            ['id_number' => 4342501029, 'class_name' => null,     'cohort_year' => null,   'status' => 'active', 'study_program_id' => 201],
        ];

        foreach ($students as $data) {
            DB::table('students')->updateOrInsert(
                ['id_number' => $data['id_number']],
                [
                    'class_name'       => $data['class_name'],
                    'cohort_year'      => $data['cohort_year'],
                    'status'           => $data['status'],
                    'study_program_id' => $data['study_program_id'],
                    'created_at'       => now(),
                    'updated_at'       => now(),
                ]
            );
        }
    }
}
