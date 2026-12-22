<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Persetujuan extends Model
{
    protected $table = 'approvals';

    protected $fillable = [
        'loan_id',
        'approver_id_number',
        'approval_status',
        'rejection_reason',
        'approval_token',
        'token_expires_at',
    ];

    protected $casts = [
        'token_expires_at' => 'datetime',
    ];

    protected $hidden = [
        'approval_token',
        'token_expires_at',
    ];

    public function loan(): BelongsTo
    {
        return $this->belongsTo(Peminjaman::class, 'loan_id', 'loan_id');
    }

    /** @deprecated use loan() */
    public function peminjaman(): BelongsTo
    {
        return $this->loan();
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'approver_id_number', 'id_number');
    }
}
