<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class ChatLog extends Model
{
    protected $primaryKey = 'id_log';
    protected $fillable = ['id_user', 'pesan_pengguna', 'balasan_bot', 'intent_terdeteksi', 'confidence_score', 'status_respon'];

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user');
    }
}