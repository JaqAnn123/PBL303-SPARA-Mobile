<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class FasilitasSeeder extends Seeder
{
    public function run(): void
    {
        $facilitiesData = [
            'GU-301'    => ['AC', 'Proyektor', 'Layar Proyektor', 'Meja Rapat', 'Kursi', 'Sound System', 'WiFi'],
            'GU-302'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'GU-306'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'GU-307'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'GU-BRAIL'  => ['AC', 'Proyektor', 'Meja Rapat', 'Kursi Rapat', 'Mikrofon', 'WiFi'],
            'AUD-FULL'  => ['AC Sentral', 'Panggung Utama', 'Videotron / Proyektor Besar', 'Sound System', 'Mikrofon Wireless', 'Podium', 'Kursi Auditorium', 'WiFi'],
            'AUD-G12'   => ['AC Sentral', 'Proyektor', 'Sound System', 'Mikrofon', 'Kursi Auditorium', 'WiFi'],
            'AUD-G34'   => ['AC Sentral', 'Proyektor', 'Sound System', 'Mikrofon', 'Kursi Auditorium', 'WiFi'],
            'AUD-G56'   => ['AC Sentral', 'Proyektor', 'Sound System', 'Mikrofon', 'Kursi Auditorium', 'WiFi'],
            'AUD-MTG'   => ['AC', 'Smart TV / Proyektor', 'Meja Rapat', 'Kursi Rapat', 'WiFi'],
            'AUD-VIP'   => ['AC', 'Sofa Tamu VIP', 'Meja Jamuan', 'Dispenser', 'WiFi'],
            'GU-UKM'    => ['AC', 'Meja Diskusi', 'Kursi', 'Papan Tulis', 'Loker', 'WiFi'],
            'TP-114'    => ['AC', 'Proyektor', 'Meja Pertemuan', 'Kursi', 'Papan Tulis', 'WiFi'],
            'TP-201'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TP-202'    => ['AC', 'Smart TV / Proyektor', 'Meja Rapat', 'Kursi', 'WiFi'],
            'TP-203'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TP-205'    => ['AC', 'Proyektor', 'Meja Rapat', 'Kursi', 'WiFi'],
            'TP-301'    => ['AC', 'Kamera Studio', 'Lighting Studio', 'Green Screen', 'Audio Mixer', 'Mikrofon', 'Peredam Suara', 'WiFi'],
            'TP-302'    => ['AC', 'Layar Bioskop / Proyektor', 'Sound System Surround', 'Kursi Theater', 'Podium', 'WiFi'],
            'TP-305'    => ['AC', 'Komputer Multimedia', 'Meja Kerja', 'Proyektor', 'WiFi'],
            'TA-7.4'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-8.2'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-8.4'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-9.2'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-9.4'    => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-10.2'   => ['AC', 'Komputer Praktikum', 'Proyektor', 'Papan Tulis', 'Jaringan LAN', 'WiFi'],
            'TA-11.3'   => ['AC', 'Proyektor', 'Papan Tulis', 'Meja & Kursi', 'WiFi'],
            'TA-11.5'   => ['AC', 'Komputer Lab', 'Meja Workspace', 'Papan Tulis', 'WiFi'],
            'TA-12.3'   => ['AC', 'Komputer Lab', 'Meja Diskusi', 'Proyektor', 'Papan Tulis', 'WiFi'],
            'TA-GALERI' => ['AC', 'Monitor Pasar Modal Real-Time', 'Komputer Simulasi Trading', 'Meja Konsultasi', 'Pojok Baca', 'WiFi'],
        ];

        foreach ($facilitiesData as $roomCode => $facilities) {
            $room = DB::table('rooms')->where('room_code', $roomCode)->first();

            if (!$room) {
                continue;
            }

            DB::table('facilities')->where('room_id', $room->room_id)->delete();

            foreach ($facilities as $facilityName) {
                DB::table('facilities')->insert([
                    'facility_name' => $facilityName,
                    'room_id'       => $room->room_id,
                    'created_at'    => now(),
                    'updated_at'    => now(),
                ]);
            }
        }
    }
}
