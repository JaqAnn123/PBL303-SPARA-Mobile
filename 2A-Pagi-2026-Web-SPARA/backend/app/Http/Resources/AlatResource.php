<?php

namespace App\Http\Resources;

use App\Support\MediaUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AlatResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'                    => $this->equipment_id,
            'equipment_id'          => $this->equipment_id,
            'equipment_code'        => $this->equipment_code,
            'equipment_name'        => $this->equipment_name,
            'equipment_description' => $this->equipment_description,
            'equipment_status'      => $this->equipment_status,
            'pic'                   => $this->picUser?->name ?? '-',
            'pic_id_number'         => $this->pic_id_number,
            'photo_path'            => MediaUrl::fromPath($this->photo_path, $request),
            'path_foto'             => MediaUrl::fromPath($this->photo_path, $request),
        ];
    }
}
