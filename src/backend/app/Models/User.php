<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    protected $fillable = ['name', 'nik', 'email', 'no_telepon', 'password', 'role'];
    protected $hidden = ['password', 'remember_token'];

    public function antreans()
    {
        return $this->hasMany(Antrean::class, 'id_user');
    }

    public function chatLogs()
    {
        return $this->hasMany(ChatLog::class, 'id_user');
    }
}