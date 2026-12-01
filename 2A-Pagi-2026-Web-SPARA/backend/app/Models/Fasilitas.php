<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Fasilitas extends Model
{
    protected $table      = 'facilities';
    protected $primaryKey = 'facility_id';

    protected $fillable = [
        'facility_name',
        'room_id',
    ];

    public function room(): BelongsTo
    {
        return $this->belongsTo(Ruangan::class, 'room_id', 'room_id');
    }
}
