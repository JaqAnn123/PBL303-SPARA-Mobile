<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            UserSeeder::class,
            DepartmentSeeder::class,
            StudyProgramSeeder::class,
            LantaiSeeder::class,
            GedungSeeder::class,
            PicSeeder::class,
            LecturerSeeder::class,
            mahasiswaSeeder::class,
            PegawaiSbumSeeder::class,
            AlatSeeder::class,
            RuanganSeeder::class,
            FasilitasSeeder::class,
            PeminjamanSeeder::class,
        ]);
    }
}
