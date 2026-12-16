<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Poli extends Model
{
    protected $table = 'polis';
    protected $primaryKey = 'id_poli';
    protected $fillable = ['nama_poli', 'deskripsi'];

    public function dokters()
    {
        return $this->hasMany(Dokter::class, 'id_poli', 'id_poli');
    }
}