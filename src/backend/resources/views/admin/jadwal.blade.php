@extends('layouts.admin')
@section('content')
@php $in = 'w-full px-3 py-2 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300'; @endphp
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Kelola Jadwal Praktik</h1>
    <p class="text-sm text-slate-500">Jadwal ini tampil pada halaman pasien saat memilih dokter.</p>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 mb-6">
    <h2 class="font-bold mb-3">Tambah Jadwal</h2>
    <form method="POST" action="{{ route('admin.jadwal.store') }}" class="grid md:grid-cols-5 gap-3">
        @csrf
        <select name="id_dokter" required class="{{ $in }} md:col-span-2">
            <option value="">— Pilih dokter —</option>
            @foreach($dokters as $d)<option value="{{ $d->id_dokter }}">{{ $d->nama_dokter }} ({{ $d->poli->nama_poli ?? '-' }})</option>@endforeach
        </select>
        <select name="hari" required class="{{ $in }}">
            @foreach($hariList as $h)<option>{{ $h }}</option>@endforeach
        </select>
        <input type="time" name="jam_mulai" required class="{{ $in }}">
        <input type="time" name="jam_selesai" required class="{{ $in }}">
        <button class="px-4 py-2 bg-orange-500 hover:bg-orange-600 text-white text-sm font-bold rounded-xl md:col-span-5">Tambah Jadwal</button>
    </form>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 overflow-x-auto">
    <table class="w-full text-left text-sm">
        <thead>
            <tr class="text-xs text-slate-500 border-b border-orange-100">
                <th class="py-2 pr-4">Dokter</th><th class="py-2 pr-4">Poli</th><th class="py-2 pr-4">Hari</th><th class="py-2 pr-4">Jam</th><th class="py-2">Aksi</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-100">
        @forelse($jadwals as $j)
            <tr class="align-top">
                <td class="py-3 pr-4 font-semibold">{{ $j->dokter->nama_dokter ?? '-' }}</td>
                <td class="py-3 pr-4">{{ $j->dokter->poli->nama_poli ?? '-' }}</td>
                <td class="py-3 pr-4">{{ $j->hari }}</td>
                <td class="py-3 pr-4">{{ $j->jam_mulai }} – {{ $j->jam_selesai }}</td>
                <td class="py-3">
                    <details class="mb-2">
                        <summary class="cursor-pointer text-orange-600 font-semibold text-xs">Edit</summary>
                        <form method="POST" action="{{ route('admin.jadwal.update', $j->id_jadwal) }}" class="mt-2 space-y-2 max-w-xs">
                            @csrf @method('PUT')
                            <select name="id_dokter" required class="{{ $in }}">
                                @foreach($dokters as $d)<option value="{{ $d->id_dokter }}" @selected($d->id_dokter == $j->id_dokter)>{{ $d->nama_dokter }}</option>@endforeach
                            </select>
                            <select name="hari" required class="{{ $in }}">
                                @foreach($hariList as $h)<option @selected($h === $j->hari)>{{ $h }}</option>@endforeach
                            </select>
                            <input type="time" name="jam_mulai" value="{{ $j->jam_mulai }}" required class="{{ $in }}">
                            <input type="time" name="jam_selesai" value="{{ $j->jam_selesai }}" required class="{{ $in }}">
                            <button class="px-3 py-1.5 bg-orange-500 text-white text-xs font-bold rounded-lg">Simpan</button>
                        </form>
                    </details>
                    <form method="POST" action="{{ route('admin.jadwal.destroy', $j->id_jadwal) }}" onsubmit="return confirm('Hapus jadwal ini?')">
                        @csrf @method('DELETE')
                        <button class="text-xs font-semibold text-red-600">Hapus</button>
                    </form>
                </td>
            </tr>
        @empty
            <tr><td colspan="5" class="py-6 text-center text-slate-400">Belum ada jadwal.</td></tr>
        @endforelse
        </tbody>
    </table>
</div>
@endsection