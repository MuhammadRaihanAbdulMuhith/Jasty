<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class Intent extends Model
{
    protected $primaryKey = 'id_intent';
    protected $fillable = ['kode_intent', 'nama_layanan', 'deskripsi_singkat', 'keywords'];

    public function response()
    {
        return $this->hasOne(KnowledgeResponse::class, 'id_intent', 'id_intent');
    }
}