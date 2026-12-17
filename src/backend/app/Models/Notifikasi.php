<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Notifikasi extends Model
{
    protected $table = 'notifikasis';
    protected $primaryKey = 'id_notifikasi';
    protected $fillable = ['id_user', 'id_konsultasi', 'judul', 'isi', 'dibaca'];
    protected $casts = ['dibaca' => 'boolean'];

    public static function kirim(int $idUser, string $judul, string $isi, ?int $idKonsultasi = null): self
    {
        return self::create([
            'id_user' => $idUser,
            'id_konsultasi' => $idKonsultasi,
            'judul' => $judul,
            'isi' => $isi,
        ]);
    }
}