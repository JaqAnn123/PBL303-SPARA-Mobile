<?php

namespace App\Http\Resources;

use App\Support\MediaUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RuanganResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $status = [
            'available' => 'tersedia',
            'maintenance' => 'maintenance',
            'unavailable' => 'tidak_tersedia',
        ][$this->room_status] ?? $this->room_status;

        return [
            'id'                => $this->room_id,
            'id_ruangan'        => $this->room_id,
            'kode_ruangan'      => $this->room_code,
            'name_ruangan'      => $this->room_name,
            'kapasitas'         => $this->capacity,
            'fasilitas'         => $this->fasilitasNames(),
            'deskripsi_ruangan' => $this->room_description,
            'status_ruangan'    => $status,
            'path_foto'         => MediaUrl::fromPath($this->photo_path, $request),
            'nomor_lantai'      => $this->floor_number,
            'id_gedung'         => $this->building_id,
            'name_gedung'       => $this->building?->building_name ?? '-',

            'pic'               => $this->picUser?->name ?? '-',
            'id_number_pic'     => $this->pic_id_number,
        ];
    }

    private function fasilitasNames(): array
    {
        return $this->facilities->pluck('facility_name')->all();
    }
}