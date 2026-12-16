<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Poli;
use Illuminate\Http\Request;

class PoliController extends Controller
{
    public function index()
    {
        $polis = Poli::withCount('dokters')->orderBy('nama_poli')->get();
        return view('admin.poli', compact('polis'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'nama_poli' => 'required|string|max:60|unique:polis,nama_poli',
            'deskripsi' => 'nullable|string|max:200',
        ]);
        Poli::create($data);
        return back()->with('success', 'Poli berhasil ditambahkan.');
    }

    public function update(Request $request, $id)
    {
        $poli = Poli::findOrFail($id);
        $data = $request->validate([
            'nama_poli' => 'required|string|max:60|unique:polis,nama_poli,' . $poli->id_poli . ',id_poli',
            'deskripsi' => 'nullable|string|max:200',
        ]);
        $poli->update($data);
        return back()->with('success', 'Poli berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $poli = Poli::withCount('dokters')->findOrFail($id);
        if ($poli->dokters_count > 0) {
            return back()->withErrors(['hapus' => 'Poli tidak dapat dihapus karena masih memiliki dokter.']);
        }
        $poli->delete();
        return back()->with('success', 'Poli berhasil dihapus.');
    }
}