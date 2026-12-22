<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class JadwaRuanganResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $persetujuans = $this->persetujuans ?? collect();
        $allApproved = $this->approval_status === 'approved'
            || ($persetujuans->isNotEmpty() && $persetujuans->every(fn ($p) => $p->approval_status === 'approved'));
        $hasRejected = $this->approval_status === 'rejected'
            || $persetujuans->contains(fn ($p) => $p->approval_status === 'rejected');

        $statusEn = $allApproved ? 'approved' : ($hasRejected ? 'rejected' : 'pending');
        $statusId = $allApproved ? 'disetujui' : ($hasRejected ? 'ditolak' : 'pending');

        $startDate = $this->start_date?->toDateString() ?? $this->activity_date?->toDateString();
        $endDate = $this->end_date?->toDateString() ?? $this->activity_date?->toDateString();

        return [
            'start_time'        => $this->start_time,
            'end_time'          => $this->end_time,
            'activity_name'     => $this->activity_name,
            'activity_type'     => $this->activity_type,
            'start_date'        => $startDate,
            'end_date'          => $endDate,
            'approval_status'   => $statusEn,
            'jam_mulai'         => $this->start_time,
            'jam_selesai'       => $this->end_time,
            'name_kegiatan'     => $this->activity_name,
            'jenis_kegiatan'    => $this->activity_type,
            'tanggal_mulai'     => $startDate,
            'tanggal_selesai'   => $endDate,
            'status_konfirmasi' => $statusId,
        ];
    }
}
