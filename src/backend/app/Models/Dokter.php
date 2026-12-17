<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Dokter extends Model
{
    protected $table = 'dokters';
    protected $primaryKey = 'id_dokter';
    protected $fillable = ['id_user', 'id_poli', 'nama_dokter', 'spesialisasi'];

    public function poli()
    {
        return $this->belongsTo(Poli::class, 'id_poli', 'id_poli');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function jadwals()
    {
        return $this->hasMany(JadwalPraktik::class, 'id_dokter', 'id_dokter');
    }
}