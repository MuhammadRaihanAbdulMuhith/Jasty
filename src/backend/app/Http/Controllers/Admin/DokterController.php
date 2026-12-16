<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Dokter;
use App\Models\Konsultasi;
use App\Models\Poli;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class DokterController extends Controller
{
    public function index()
    {
        $dokters = Dokter::with(['poli', 'user'])->orderBy('nama_dokter')->get();
        $polis = Poli::orderBy('nama_poli')->get();
        return view('admin.dokter', compact('dokters', 'polis'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'nama_dokter' => 'required|string|max:100',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:8',
            'no_telepon' => 'nullable|string|max:15',
            'id_poli' => 'required|exists:polis,id_poli',
            'spesialisasi' => 'nullable|string|max:100',
        ]);

        DB::transaction(function () use ($data) {
            $user = User::create([
                'name' => $data['nama_dokter'],
                'email' => $data['email'],
                'no_telepon' => $data['no_telepon'] ?? null,
                'password' => Hash::make($data['password']),
                'role' => 'nakes',
            ]);
            Dokter::create([
                'id_user' => $user->id,
                'id_poli' => $data['id_poli'],
                'nama_dokter' => $data['nama_dokter'],
                'spesialisasi' => $data['spesialisasi'] ?? null,
            ]);
        });

        return back()->with('success', 'Dokter berhasil ditambahkan beserta akun login-nya.');
    }

    public function update(Request $request, $id)
    {
        $dokter = Dokter::with('user')->findOrFail($id);
        $data = $request->validate([
            'nama_dokter' => 'required|string|max:100',
            'email' => 'required|email|unique:users,email,' . $dokter->id_user,
            'password' => 'nullable|string|min:8',
            'no_telepon' => 'nullable|string|max:15',
            'id_poli' => 'required|exists:polis,id_poli',
            'spesialisasi' => 'nullable|string|max:100',
        ]);

        DB::transaction(function () use ($dokter, $data) {
            $dokter->update([
                'nama_dokter' => $data['nama_dokter'],
                'id_poli' => $data['id_poli'],
                'spesialisasi' => $data['spesialisasi'] ?? null,
            ]);
            $user = $dokter->user;
            $user->name = $data['nama_dokter'];
            $user->email = $data['email'];
            $user->no_telepon = $data['no_telepon'] ?? null;
            if (!empty($data['password'])) {
                $user->password = Hash::make($data['password']);
            }
            $user->save();
        });

        return back()->with('success', 'Data dokter berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $dokter = Dokter::with('user')->findOrFail($id);

        if (Konsultasi::where('id_dokter', $dokter->id_dokter)->exists()) {
            return back()->withErrors(['hapus' => 'Dokter tidak dapat dihapus karena sudah memiliki riwayat konsultasi.']);
        }

        DB::transaction(function () use ($dokter) {
            $user = $dokter->user;
            $dokter->jadwals()->delete();
            $dokter->delete();
            $user?->delete();
        });

        return back()->with('success', 'Dokter berhasil dihapus.');
    }
}