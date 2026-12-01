<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Lantai extends Model
{
    protected $table      = 'floors';
    protected $primaryKey = 'id';

    protected $fillable = [
        'floor_number',
        'floor_name',
    ];

    public function rooms(): HasMany
    {
        return $this->hasMany(Ruangan::class, 'floor_number', 'floor_number');
    }
}
