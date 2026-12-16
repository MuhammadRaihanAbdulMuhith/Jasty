<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PesanKonsultasi extends Model
{
    protected $table = 'pesan_konsultasis';
    protected $primaryKey = 'id_pesan';
    protected $fillable = ['id_konsultasi', 'id_pengirim', 'peran_pengirim', 'isi', 'dibaca'];
    protected $casts = ['dibaca' => 'boolean'];

    public function pengirim()
    {
        return $this->belongsTo(User::class, 'id_pengirim');
    }

    public function format(): array
    {
        $waktu = $this->created_at->copy()->timezone('Asia/Jakarta');

        return [
            'id_pesan' => $this->id_pesan,
            'id_konsultasi' => $this->id_konsultasi,
            'peran' => $this->peran_pengirim,
            'nama' => $this->pengirim?->name ?? '-',
            'isi' => $this->isi,
            'waktu' => $waktu->format('H.i'),
            'tanggal' => $waktu->format('d M Y'),
        ];
    }
}