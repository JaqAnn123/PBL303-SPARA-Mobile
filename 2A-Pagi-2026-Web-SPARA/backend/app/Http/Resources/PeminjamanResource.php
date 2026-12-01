<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PeminjamanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $picUser = $this->ruangan?->picUser ?? $this->alat?->picUser ?? null;

        return [
            'loan_id'         => $this->loan_id,
            'equipment_id'    => $this->equipment_id,
            'room_id'         => $this->room_id,
            'peminjam'        => $this->peminjam?->name ?? null,
            'phone_peminjam'  => $this->peminjam?->phone_number ?? null,
            'activity_name'   => $this->activity_name,
            'activity_type'   => $this->activity_type,
            'activity_date'   => $this->activity_date?->toDateString(),
            'start_date'      => $this->start_date?->toDateString(),
            'end_date'        => $this->end_date?->toDateString(),
            'start_time'      => $this->start_time,
            'end_time'        => $this->end_time,
            'notes'           => $this->notes,
            'head_reason'     => $this->head_reason,
            'equipment'       => $this->alat?->equipment_name ?? ($this->equipment_id ? 'Equipment #' . $this->equipment_id : null),
            'room'            => $this->ruangan?->room_name ?? $this->ruangan?->room_code ?? ($this->room_id ? 'Room #' . $this->room_id : null),
            'pic'             => $picUser?->name ?? null,
            'phone_pic'       => $picUser?->phone_number ?? null,
            'approval_status' => $this->approval_status,
            'persetujuans'    => PersetujuanResource::collection($this->whenLoaded('persetujuans')),
            'created_on'      => $this->created_on,
        ];
    }
}
