<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DepartmentSeeder extends Seeder
{
    public function run(): void
    {
        $departments = [
            ['department_id' => 1, 'department_name' => 'Teknik Informatika'],
            ['department_id' => 2, 'department_name' => 'Teknik Mesin'],
            ['department_id' => 3, 'department_name' => 'Teknik Elektro'],
            ['department_id' => 4, 'department_name' => 'Manajemen dan Bisnis'],
        ];

        foreach ($departments as $department) {
            DB::table('departments')->updateOrInsert(
                ['department_id' => $department['department_id']],
                ['department_name' => $department['department_name'], 'created_at' => now(), 'updated_at' => now()]
            );
        }
    }
}
