<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PegawaiSbum extends Model
{
    protected $table      = 'sbum_employees';
    protected $primaryKey = 'id_number';
    public    $incrementing = false;

    protected $fillable = [
        'id_number',
        'role',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_number', 'id_number');
    }
}
