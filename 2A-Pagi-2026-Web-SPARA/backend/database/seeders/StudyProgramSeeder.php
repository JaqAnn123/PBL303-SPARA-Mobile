<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class StudyProgramSeeder extends Seeder
{
    public function run(): void
    {
        $programs = [
            ['study_program_id' => 101, 'study_program_name' => 'D3 Teknik Informatika',  'department_id' => 1],
            ['study_program_id' => 102, 'study_program_name' => 'D3 Teknologi Geomatika', 'department_id' => 1],
            ['study_program_id' => 103, 'study_program_name' => 'D4 Animasi',    'department_id' => 1],
            ['study_program_id' => 104, 'study_program_name' => 'D4 Teknologi Rekayasa Multimedia',      'department_id' => 1],
            ['study_program_id' => 105, 'study_program_name' => 'D4 Teknologi Rekayasa Keamanan Siber',  'department_id' => 1],
            ['study_program_id' => 106, 'study_program_name' => 'D4 Teknologi Rekayasa Perangkat Lunak',   'department_id' => 1],
            ['study_program_id' => 107, 'study_program_name' => 'D4 Teknologi Permainan','department_id' => 1],
            ['study_program_id' => 108, 'study_program_name' => 'S2 Teknik Komputer',        'department_id' => 1],
            ['study_program_id' => 201, 'study_program_name' => 'D3 Teknik Mesin', 'department_id' => 2],
            ['study_program_id' => 202, 'study_program_name' => 'D3 Teknik Perawatan Pesawat Udara', 'department_id' => 2],
            ['study_program_id' => 203, 'study_program_name' => 'D4 Teknologi Rekayasa Konstruksi Perkapalan', 'department_id' => 2],
            ['study_program_id' => 204, 'study_program_name' => 'D4 Teknologi Rekayasa Pengelasan dan Fabrikasi', 'department_id' => 2],
            ['study_program_id' => 205, 'study_program_name' => 'D4 Teknologi Rekayasa Metalurgi', 'department_id' => 2],            
            ['study_program_id' => 301, 'study_program_name' => 'D3 Teknik Elektronika Manufaktur', 'department_id' => 3],
            ['study_program_id' => 302, 'study_program_name' => 'D3 Teknik Instrumentasi', 'department_id' => 3],
            ['study_program_id' => 303, 'study_program_name' => 'D4 Teknologi Rekayasa Pembangkit Energi', 'department_id' => 3],
            ['study_program_id' => 304, 'study_program_name' => 'D4 Teknologi Rekayasa Elektronika', 'department_id' => 3],
            ['study_program_id' => 305, 'study_program_name' => 'D4 Teknik Mekatronika', 'department_id' => 3],
            ['study_program_id' => 306, 'study_program_name' => 'D4 Teknologi Rekayasa Robotika', 'department_id' => 3],
            ['study_program_id' => 401, 'study_program_name' => 'D2 Distribusi Barang', 'department_id' => 4],
            ['study_program_id' => 402, 'study_program_name' => 'D3 Akuntansi', 'department_id' => 4],
            ['study_program_id' => 403, 'study_program_name' => 'D4 Akuntansi Manajerial', 'department_id' => 4],
            ['study_program_id' => 404, 'study_program_name' => 'D4 Administrasi Bisnis Terapan', 'department_id' => 4],
            ['study_program_id' => 405, 'study_program_name' => 'D4 Logistik Perdagangan Internasional', 'department_id' => 4],
        ];

        foreach ($programs as $program) {
            DB::table('study_programs')->updateOrInsert(
                ['study_program_id' => $program['study_program_id']],
                [
                    'study_program_name' => $program['study_program_name'],
                    'department_id'      => $program['department_id'],
                    'created_at'         => now(),
                    'updated_at'         => now(),
                ]
            );
        }
    }
}
