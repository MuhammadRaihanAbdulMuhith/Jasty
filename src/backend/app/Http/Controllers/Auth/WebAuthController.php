<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class WebAuthController extends Controller
{
    public function home()
    {
        if (!Auth::check()) {
            return redirect()->route('login');
        }
        return $this->arahkan(Auth::user());
    }

    public function showLogin()
    {
        if (Auth::check()) {
            return $this->arahkan(Auth::user());
        }
        return view('auth.login');
    }

    public function login(Request $request)
    {
        $kredensial = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        if (!Auth::attempt($kredensial)) {
            return back()->withErrors(['email' => 'Email atau kata sandi tidak valid.'])->onlyInput('email');
        }

        $request->session()->regenerate();
        $user = Auth::user();

        // Pasien memakai aplikasi mobile, bukan portal web.
        if (!in_array($user->role, ['nakes', 'petugas'], true)) {
            Auth::logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();
            return back()->withErrors(['email' => 'Akun pasien masuk melalui aplikasi mobile JASTY.'])->onlyInput('email');
        }

        return $this->arahkan($user);
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect()->route('login');
    }

    // Deteksi role otomatis: dokter ke portal dokter, petugas ke portal petugas.
    private function arahkan($user)
    {
        return $user->role === 'nakes'
            ? redirect()->route('dokter.dashboard')
            : redirect()->route('admin.dashboard');
    }
}