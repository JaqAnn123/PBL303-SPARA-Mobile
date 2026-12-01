<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\{BelongsTo, HasMany};

class Ruangan extends Model
{
    protected $table      = 'rooms';
    protected $primaryKey = 'room_id';

    protected $fillable = [
        'room_code',
        'room_name',
        'capacity',
        'room_description',
        'room_status',
        'floor_number',
        'building_id',
        'pic_id_number',
        'photo_path',
    ];

    public function facilities(): HasMany
    {
        return $this->hasMany(Fasilitas::class, 'room_id', 'room_id');
    }

    public function floor(): BelongsTo
    {
        return $this->belongsTo(Lantai::class, 'floor_number', 'floor_number');
    }

    public function building(): BelongsTo
    {
        return $this->belongsTo(Gedungs::class, 'building_id', 'building_id');
    }

    public function picUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'pic_id_number', 'id_number');
    }

    public function loans(): HasMany
    {
        return $this->hasMany(Peminjaman::class, 'room_id', 'room_id');
    }
}
