<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Konsultasi;
use App\Models\PesanKonsultasi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class NakesController extends Controller
{
    public function loginForm()
    {
        return view('nakes.login');
    }

    public function login(Request $request)
    {
        $cred = $request->validate(['email' => 'required|email', 'password' => 'required']);

        if (Auth::attempt($cred + ['role' => 'nakes'])) {
            $request->session()->regenerate();
            return redirect()->route('nakes.index');
        }

        return back()->withErrors(['email' => 'Email/kata sandi salah, atau akun bukan tenaga kesehatan.'])->onlyInput('email');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect()->route('nakes.login');
    }

    public function index()
    {
        $konsultasis = Konsultasi::with('user')
            ->where('nama_dokter', Auth::user()->name)
            ->latest()->get();

        return view('nakes.index', compact('konsultasis'));
    }

    // Nakes hanya bisa membuka konsultasi yang ditujukan kepadanya (selain itu 404).
    private function milik($id): Konsultasi
    {
        return Konsultasi::with('user')
            ->where('nama_dokter', Auth::user()->name)
            ->findOrFail($id);
    }

    public function show($id)
    {
        $k = $this->milik($id);
        $pesan = $k->pesan()->get();
        return view('nakes.show', compact('k', 'pesan'));
    }

    public function kirim(Request $request, $id)
    {
        $k = $this->milik($id);
        $data = $request->validate([
            'isi_pesan' => 'required|string|max:2000',
            'arahan' => 'nullable|in:Pemeriksaan langsung,Rujukan,Tanpa tindak lanjut',
        ]);

        if ($k->status === 'Selesai') {
            return back()->withErrors(['isi_pesan' => 'Konsultasi sudah selesai.']);
        }

        $isi = trim($data['isi_pesan']);
        if (!empty($data['arahan'])) {
            $isi = '[Arahan: ' . $data['arahan'] . '] ' . $isi;
        }

        PesanKonsultasi::create([
            'id_konsultasi' => $k->id_konsultasi,
            'id_pengirim' => Auth::id(),
            'peran' => 'nakes',
            'isi_pesan' => $isi,
        ]);

        if ($k->status === 'Menunggu') {
            $k->update(['status' => 'Berlangsung']);
        }

        return back();
    }

    public function selesai($id)
    {
        $k = $this->milik($id);
        $k->update(['status' => 'Selesai', 'waktu_selesai' => now()]);
        return back()->with('success', 'Konsultasi diselesaikan.');
    }
}