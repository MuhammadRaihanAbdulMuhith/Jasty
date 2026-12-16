<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Dokter;
use App\Models\JadwalPraktik;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class JadwalController extends Controller
{
    private function aturan(): array
    {
        return [
            'id_dokter' => 'required|exists:dokters,id_dokter',
            'hari' => ['required', Rule::in(JadwalPraktik::HARI)],
            'jam_mulai' => 'required|date_format:H:i',
            'jam_selesai' => 'required|date_format:H:i|after:jam_mulai',
        ];
    }

    public function index()
    {
        $urut = array_flip(JadwalPraktik::HARI);
        $jadwals = JadwalPraktik::with('dokter.poli')->get()
            ->sortBy(fn ($j) => ($j->dokter->nama_dokter ?? '') . ($urut[$j->hari] ?? 9) . $j->jam_mulai)
            ->values();
        $dokters = Dokter::with('poli')->orderBy('nama_dokter')->get();
        $hariList = JadwalPraktik::HARI;
        return view('admin.jadwal', compact('jadwals', 'dokters', 'hariList'));
    }

    public function store(Request $request)
    {
        JadwalPraktik::create($request->validate($this->aturan()));
        return back()->with('success', 'Jadwal praktik berhasil ditambahkan.');
    }

    public function update(Request $request, $id)
    {
        JadwalPraktik::findOrFail($id)->update($request->validate($this->aturan()));
        return back()->with('success', 'Jadwal praktik berhasil diperbarui.');
    }

    public function destroy($id)
    {
        JadwalPraktik::findOrFail($id)->delete();
        return back()->with('success', 'Jadwal praktik berhasil dihapus.');
    }
}