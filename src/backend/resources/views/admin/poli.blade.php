@extends('layouts.admin')
@section('content')
@php $in = 'w-full px-3 py-2 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300'; @endphp
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Kelola Data Poli</h1>
    <p class="text-sm text-slate-500">Poli yang dikelola di sini akan muncul pada halaman Konsultasi Online pasien.</p>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 mb-6">
    <h2 class="font-bold mb-3">Tambah Poli</h2>
    <form method="POST" action="{{ route('admin.poli.store') }}" class="grid md:grid-cols-3 gap-3">
        @csrf
        <input name="nama_poli" required placeholder="Nama poli (mis. Poli Umum)" class="{{ $in }}">
        <input name="deskripsi" placeholder="Deskripsi singkat" class="{{ $in }}">
        <button class="px-4 py-2 bg-orange-500 hover:bg-orange-600 text-white text-sm font-bold rounded-xl">Tambah</button>
    </form>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 overflow-x-auto">
    <table class="w-full text-left text-sm">
        <thead>
            <tr class="text-xs text-slate-500 border-b border-orange-100">
                <th class="py-2 pr-4">Nama Poli</th><th class="py-2 pr-4">Deskripsi</th><th class="py-2 pr-4">Dokter</th><th class="py-2">Aksi</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-100">
        @forelse($polis as $p)
            <tr class="align-top">
                <td class="py-3 pr-4 font-semibold">{{ $p->nama_poli }}</td>
                <td class="py-3 pr-4 text-slate-600">{{ $p->deskripsi ?? '-' }}</td>
                <td class="py-3 pr-4">{{ $p->dokters_count }} dokter</td>
                <td class="py-3">
                    <details class="mb-2">
                        <summary class="cursor-pointer text-orange-600 font-semibold text-xs">Edit</summary>
                        <form method="POST" action="{{ route('admin.poli.update', $p->id_poli) }}" class="mt-2 space-y-2 max-w-xs">
                            @csrf @method('PUT')
                            <input name="nama_poli" value="{{ $p->nama_poli }}" required class="{{ $in }}">
                            <input name="deskripsi" value="{{ $p->deskripsi }}" class="{{ $in }}">
                            <button class="px-3 py-1.5 bg-orange-500 text-white text-xs font-bold rounded-lg">Simpan</button>
                        </form>
                    </details>
                    <form method="POST" action="{{ route('admin.poli.destroy', $p->id_poli) }}" onsubmit="return confirm('Hapus poli ini?')">
                        @csrf @method('DELETE')
                        <button class="text-xs font-semibold text-red-600">Hapus</button>
                    </form>
                </td>
            </tr>
        @empty
            <tr><td colspan="4" class="py-6 text-center text-slate-400">Belum ada poli.</td></tr>
        @endforelse
        </tbody>
    </table>
</div>
@endsection