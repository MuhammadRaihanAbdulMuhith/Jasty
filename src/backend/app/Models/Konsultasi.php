<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Konsultasi extends Model
{
    protected $table = 'konsultasis';
    protected $primaryKey = 'id_konsultasi';
    protected $fillable = ['id_user', 'poli', 'nama_dokter', 'keluhan', 'tanggapan_dokter', 'status'];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }
}