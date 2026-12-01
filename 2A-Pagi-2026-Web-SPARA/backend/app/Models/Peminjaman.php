<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\{BelongsTo, HasMany};

class Peminjaman extends Model
{
    protected $table      = 'loans';
    protected $primaryKey = 'loan_id';

    protected $fillable = [
        'activity_name',
        'activity_type',
        'activity_date',
        'start_date',
        'end_date',
        'start_time',
        'end_time',
        'notes',
        'head_reason',
        'approval_status',
        'borrower_id',
        'equipment_id',
        'room_id',
        'created_on',
        'modified_on',
    ];

    protected function casts(): array
    {
        return [
            'activity_date' => 'date',
            'start_date'    => 'date',
            'end_date'      => 'date',
            'created_on'    => 'datetime',
            'modified_on'   => 'datetime',
        ];
    }

    public function peminjam(): BelongsTo
    {
        return $this->belongsTo(User::class, 'borrower_id', 'id_number');
    }

    public function alat(): BelongsTo
    {
        return $this->belongsTo(Alat::class, 'equipment_id', 'equipment_id');
    }

    public function ruangan(): BelongsTo
    {
        return $this->belongsTo(Ruangan::class, 'room_id', 'room_id');
    }

    public function persetujuans(): HasMany
    {
        return $this->hasMany(Persetujuan::class, 'loan_id', 'loan_id');
    }
}
