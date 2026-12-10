@extends('layouts.admin')
@section('content')
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Data Pasien Terdaftar</h1>
    <p class="text-sm text-slate-500">Daftar pasien yang terdaftar antrean pada <span class="font-semibold text-orange-600">{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</span>.</p>
</div>
<div class="bg-white p-6 rounded-2xl border border-orange-100">
    <table class="w-full text-left text-sm">
        <thead>
            <tr class="text-xs text-slate-400 border-b border-orange-100">
                <th class="py-3">Nama Lengkap</th>
                <th>NIK</th>
                <th>Email</th>
                <th>Total Kunjungan</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-50">
            @forelse($pasiens as $p)
            <tr>
                <td class="py-3 font-semibold">{{ $p->name }}</td>
                <td class="text-xs text-slate-500">{{ $p->nik }}</td>
                <td>{{ $p->email }}</td>
                <td>{{ $p->antreans_count }} kali</td>
            </tr>
            @empty
            <tr>
                <td colspan="4" class="py-8 text-center text-xs text-slate-400">
                    Belum ada pasien yang mendaftar di {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}.
                </td>
            </tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection