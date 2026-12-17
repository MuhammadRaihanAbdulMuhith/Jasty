@extends('layouts.admin')
@section('content')
@php $in = 'w-full px-3 py-2 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300'; @endphp
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Kelola Data Dokter</h1>
    <p class="text-sm text-slate-500">Menambah dokter juga membuat akun login dokter (email dan kata sandi) untuk portal dokter.</p>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 mb-6">
    <h2 class="font-bold mb-3">Tambah Dokter</h2>
    <form method="POST" action="{{ route('admin.dokter.store') }}" class="grid md:grid-cols-3 gap-3">
        @csrf
        <input name="nama_dokter" required placeholder="Nama dokter (mis. dr. Andi)" class="{{ $in }}">
        <input type="email" name="email" required placeholder="Email login" class="{{ $in }}">
        <input type="password" name="password" required minlength="8" placeholder="Kata sandi (min. 8)" class="{{ $in }}">
        <select name="id_poli" required class="{{ $in }}">
            <option value="">— Pilih poli —</option>
            @foreach($polis as $p)<option value="{{ $p->id_poli }}">{{ $p->nama_poli }}</option>@endforeach
        </select>
        <input name="spesialisasi" placeholder="Spesialisasi (opsional)" class="{{ $in }}">
        <input name="no_telepon" placeholder="No. telepon (opsional)" class="{{ $in }}">
        <button class="px-4 py-2 bg-orange-500 hover:bg-orange-600 text-white text-sm font-bold rounded-xl md:col-span-3">Tambah Dokter</button>
    </form>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 overflow-x-auto">
    <table class="w-full text-left text-sm">
        <thead>
            <tr class="text-xs text-slate-500 border-b border-orange-100">
                <th class="py-2 pr-4">Dokter</th><th class="py-2 pr-4">Poli</th><th class="py-2 pr-4">Email</th><th class="py-2">Aksi</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-100">
        @forelse($dokters as $d)
            <tr class="align-top">
                <td class="py-3 pr-4"><div class="font-semibold">{{ $d->nama_dokter }}</div><div class="text-xs text-slate-500">{{ $d->spesialisasi ?? '-' }}</div></td>
                <td class="py-3 pr-4">{{ $d->poli->nama_poli ?? '-' }}</td>
                <td class="py-3 pr-4 text-slate-600">{{ $d->user->email ?? '-' }}</td>
                <td class="py-3">
                    <details class="mb-2">
                        <summary class="cursor-pointer text-orange-600 font-semibold text-xs">Edit</summary>
                        <form method="POST" action="{{ route('admin.dokter.update', $d->id_dokter) }}" class="mt-2 space-y-2 max-w-xs">
                            @csrf @method('PUT')
                            <input name="nama_dokter" value="{{ $d->nama_dokter }}" required class="{{ $in }}">
                            <input type="email" name="email" value="{{ $d->user->email ?? '' }}" required class="{{ $in }}">
                            <input type="password" name="password" minlength="8" placeholder="Kata sandi baru (kosongkan bila tetap)" class="{{ $in }}">
                            <select name="id_poli" required class="{{ $in }}">
                                @foreach($polis as $p)<option value="{{ $p->id_poli }}" @selected($p->id_poli == $d->id_poli)>{{ $p->nama_poli }}</option>@endforeach
                            </select>
                            <input name="spesialisasi" value="{{ $d->spesialisasi }}" placeholder="Spesialisasi" class="{{ $in }}">
                            <input name="no_telepon" value="{{ $d->user->no_telepon ?? '' }}" placeholder="No. telepon" class="{{ $in }}">
                            <button class="px-3 py-1.5 bg-orange-500 text-white text-xs font-bold rounded-lg">Simpan</button>
                        </form>
                    </details>
                    <form method="POST" action="{{ route('admin.dokter.destroy', $d->id_dokter) }}" onsubmit="return confirm('Hapus dokter ini beserta akunnya?')">
                        @csrf @method('DELETE')
                        <button class="text-xs font-semibold text-red-600">Hapus</button>
                    </form>
                </td>
            </tr>
        @empty
            <tr><td colspan="4" class="py-6 text-center text-slate-400">Belum ada dokter.</td></tr>
        @endforelse
        </tbody>
    </table>
</div>
@endsection