<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ListPersetujuanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id_persetujuan'   => $this->id,
            'loan_id'          => $this->loan_id,

            // Loan details
            'activity_name'    => $this->loan?->activity_name    ?? null,
            'activity_type'    => $this->loan?->activity_type    ?? null,
            'activity_date'    => $this->loan?->activity_date?->toDateString() ?? null,
            'start_time'       => $this->loan?->start_time       ?? null,
            'end_time'         => $this->loan?->end_time         ?? null,

            // Room / Equipment
            'equipment_id'     => $this->loan?->equipment_id     ?? null,
            'room_id'          => $this->loan?->room_id          ?? null,
            'equipment_code'   => $this->loan?->alat?->equipment_code ?? null,
            'equipment_name'   => $this->loan?->alat?->equipment_name ?? null,
            'room_code'        => $this->loan?->ruangan?->room_code   ?? null,
            'room_name'        => $this->loan?->ruangan?->room_name   ?? null,
            'pic'              => $this->loan?->ruangan?->picUser?->name
                               ?? $this->loan?->alat?->picUser?->name
                               ?? null,

            // Approval
            'approval_status'  => $this->approval_status,
            'rejection_reason' => $this->rejection_reason,

            // Borrower
            'peminjam'         => $this->loan?->peminjam?->name         ?? null,
            'email_peminjam'   => $this->loan?->peminjam?->email        ?? null,
            'phone_peminjam'   => $this->loan?->peminjam?->phone_number ?? null,
            'role_peminjam'    => $this->loan?->peminjam?->role         ?? null,
            'notes'            => $this->loan?->notes                   ?? null,

            // Approver
            'approver'         => $this->user?->name  ?? null,
            'approver_role'    => $this->user?->role  ?? null,
        ];
    }
}
