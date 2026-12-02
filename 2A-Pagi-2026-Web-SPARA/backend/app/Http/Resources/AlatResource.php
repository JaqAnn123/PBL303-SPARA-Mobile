<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AlatResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'          => $this->equipment_id,
            'kode_alat'   => $this->equipment_code,
            'name_alat'   => $this->equipment_name,
            'deskripsi_alat' => $this->equipment_description,
            'status_alat' => $this->equipment_status === 'available' ? 'tersedia' : $this->equipment_status,
            'pic'         => $this->picUser?->name ?? '-',
            'id_number_pic' => $this->pic_id_number,
            'path_foto'      => $this->photo_path
            ? asset('storage/' . $this->photo_path)
            : null,
        ];
    }
}