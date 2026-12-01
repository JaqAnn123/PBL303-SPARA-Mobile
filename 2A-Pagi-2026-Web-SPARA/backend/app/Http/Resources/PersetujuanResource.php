<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PersetujuanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'              => $this->id,
            'loan_id'         => $this->loan_id,
            'approval_status' => $this->approval_status,
            'rejection_reason'=> $this->rejection_reason,
            'approver'        => $this->user?->name ?? null,
            'approver_role'   => $this->user?->role ?? null,
            'approver_phone'  => $this->user?->phone_number ?? null,
        ];
    }
}
