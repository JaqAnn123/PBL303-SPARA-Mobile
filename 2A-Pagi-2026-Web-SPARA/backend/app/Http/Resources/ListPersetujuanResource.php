<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ListPersetujuanResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $loan = $this->loan;
        $room = $loan?->ruangan;
        $equipment = $loan?->alat;
        $borrower = $loan?->peminjam;
        $status = [
            'pending' => 'menunggu',
            'approved' => 'disetujui',
            'rejected' => 'ditolak',
        ][$this->approval_status] ?? $this->approval_status;

        return [
            'id_persetujuan' => $this->id,
            'name_kegiatan' => $loan?->activity_name,
            'jenis_kegiatan' => $loan?->activity_type,
            'hari_tanggal' => $loan?->activity_date?->toDateString(),
            'jam_mulai' => $loan?->start_time,
            'jam_selesai' => $loan?->end_time,
            'id_alat' => $loan?->equipment_id,
            'id_ruangan' => $loan?->room_id,
            'kode_alat' => $equipment?->equipment_code,
            'kode_ruangan' => $room?->room_code,
            'name_ruangan' => $room?->room_name,
            'pic' => $room?->picUser?->name ?? $equipment?->picUser?->name,
            'status_persetujuan' => $status,
            'peminjam' => $borrower?->name,
            'email_peminjam' => $borrower?->email,
            'nomor_telephone_peminjam' => $borrower?->phone_number,
            'role_peminjam' => $borrower?->role,
            'keterangan' => $loan?->notes,
            'penyetuju' => $this->user?->name,
            'role_penyetuju' => $this->user?->role,
        ];
    }
}
