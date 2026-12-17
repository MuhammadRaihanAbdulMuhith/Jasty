<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Konsultasi extends Model
{
    protected $table = 'konsultasis';
    protected $primaryKey = 'id_konsultasi';
    protected $fillable = [
        'id_user', 'id_dokter', 'poli', 'nama_dokter', 'keluhan',
        'tanggapan_dokter', 'status', 'status_konsultasi',
        'kategori_keluhan', 'skor_kategori',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }

    public function dokter()
    {
        return $this->belongsTo(Dokter::class, 'id_dokter', 'id_dokter');
    }

    public function pesan()
    {
        return $this->hasMany(PesanKonsultasi::class, 'id_konsultasi', 'id_konsultasi');
    }
}