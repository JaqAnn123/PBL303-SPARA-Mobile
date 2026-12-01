<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Gedungs extends Model
{
    protected $table      = 'buildings';
    protected $primaryKey = 'building_id';

    protected $fillable = [
        'building_name',
    ];

    public function rooms(): HasMany
    {
        return $this->hasMany(Ruangan::class, 'building_id', 'building_id');
    }
}
