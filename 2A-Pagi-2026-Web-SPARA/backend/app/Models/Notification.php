<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Notification extends Model
{
    protected $table = 'notifications';

    protected $fillable = [
        'id_number',
        'type',
        'title',
        'message',
        'loan_id',
        'read_at',
    ];

    protected $casts = [
        'read_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_number', 'id_number');
    }

    public function loan(): BelongsTo
    {
        return $this->belongsTo(Peminjaman::class, 'loan_id', 'loan_id');
    }
}
