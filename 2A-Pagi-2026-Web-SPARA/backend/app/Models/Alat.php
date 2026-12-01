<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\{BelongsTo, HasMany};

class Alat extends Model
{
    protected $table      = 'equipment';
    protected $primaryKey = 'equipment_id';

    protected $fillable = [
        'equipment_code',
        'equipment_name',
        'equipment_description',
        'equipment_status',
        'pic_id_number',
        'photo_path',
    ];

    public function picUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'pic_id_number', 'id_number');
    }

    public function loans(): HasMany
    {
        return $this->hasMany(Peminjaman::class, 'equipment_id', 'equipment_id');
    }
}
