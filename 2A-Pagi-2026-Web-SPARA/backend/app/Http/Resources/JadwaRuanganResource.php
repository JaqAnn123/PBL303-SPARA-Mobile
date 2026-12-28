<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class JadwaRuanganResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $approvals    = $this->persetujuans ?? collect();
        $allApproved  = $approvals->isNotEmpty() && $approvals->every(fn ($p) => $p->approval_status === 'approved');
        $hasRejected  = $approvals->contains(fn ($p) => $p->approval_status === 'rejected');

        return [
            'start_time'      => $this->start_time,
            'end_time'        => $this->end_time,
            'activity_name'   => $this->activity_name,
            'activity_type'   => $this->activity_type,
            'start_date'      => $this->start_date?->toDateString() ?? $this->activity_date?->toDateString(),
            'end_date'        => $this->end_date?->toDateString()   ?? $this->activity_date?->toDateString(),
            'approval_status' => $allApproved ? 'approved' : ($hasRejected ? 'rejected' : 'pending'),
        ];
    }
}
