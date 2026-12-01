<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\{BelongsTo};

class Mahasiswa extends Model
{
    protected $table      = 'students';
    protected $primaryKey = 'id_number';
    public    $incrementing = false;

    protected $fillable = [
        'id_number',
        'class_name',
        'cohort_year',
        'status',
        'study_program_id',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_number', 'id_number');
    }

    public function studyProgram(): BelongsTo
    {
        return $this->belongsTo(ProgramStudi::class, 'study_program_id', 'study_program_id');
    }
}
