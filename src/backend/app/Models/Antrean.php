<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class Antrean extends Model
{
    protected $primaryKey = 'id_antrean';
    protected $fillable = ['id_user', 'nama_pasien', 'nomor_antrean', 'puskesmas', 'poli', 'penjamin', 'tanggal_kunjungan', 'jam_estimasi', 'status_kehadiran'];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }
}