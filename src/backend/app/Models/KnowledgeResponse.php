<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class KnowledgeResponse extends Model
{
    protected $primaryKey = 'id_response';
    protected $fillable = ['id_intent', 'id_admin', 'teks_jawaban', 'tanggal_verifikasi'];

    public function intent()
    {
        return $this->belongsTo(Intent::class, 'id_intent', 'id_intent');
    }
}