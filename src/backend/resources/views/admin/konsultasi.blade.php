@extends('layouts.admin')
@section('content')
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Konsultasi Dokter</h1>
    <p class="text-sm text-slate-500">Daftar keluhan pasien dari aplikasi mobile JASTY pada <span class="font-semibold text-orange-600">{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</span>.</p>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100 overflow-x-auto">
    <table class="w-full text-left text-sm border-collapse border border-orange-200">
        <thead>
            <tr class="bg-orange-50/70 text-xs text-slate-500 border-b border-orange-200">
                <th class="py-3 px-4 border-r border-orange-200">Pasien</th>
                <th class="py-3 px-4 border-r border-orange-200">Poli & Dokter</th>
                <th class="py-3 px-4 border-r border-orange-200">Keluhan Pasien</th>
                <th class="py-3 px-4 border-r border-orange-200">Tanggapan Dokter</th>
                <th class="py-3 px-4 text-center">Status</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-200">
            @forelse($konsultasis as $k)
            <tr class="align-top">
                <td class="py-3.5 px-4 border-r border-orange-200">
                    <div class="font-semibold">{{ $k->pasien->name ?? 'Pasien' }}</div>
                    <div class="text-xs text-slate-400">{{ $k->created_at->format('d M Y H:i') }}</div>
                </td>
                <td class="py-3.5 px-4 border-r border-orange-200">
                    <div class="font-semibold text-orange-600">{{ $k->poli }}</div>
                    <div class="text-xs text-slate-500">{{ $k->nama_dokter }}</div>
                </td>
                <td class="py-3.5 px-4 border-r border-orange-200 text-xs text-slate-700 max-w-xs">
                    {{ $k->keluhan }}
                </td>
                <td class="py-3.5 px-4 border-r border-orange-200">
                    <form method="POST" action="{{ route('admin.konsultasi.balas', $k->id_konsultasi) }}" class="space-y-2">
                        @csrf @method('PATCH')
                        <input type="hidden" name="puskesmas" value="{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}">
                        <textarea name="tanggapan_dokter" rows="2" class="w-full p-2 text-xs rounded-xl border border-orange-200">{{ $k->tanggapan_dokter }}</textarea>
                        <button class="px-3 py-1.5 bg-orange-500 text-white text-xs font-semibold rounded-lg">Perbarui Balasan</button>
                    </form>
                </td>
                <td class="py-3.5 px-4 text-center">
                    <span class="px-2.5 py-1 rounded-full text-xs font-bold bg-emerald-50 text-emerald-700">
                        {{ $k->status }}
                    </span>
                </td>
            </tr>
            @empty
            <tr>
                <td colspan="5" class="py-8 text-center text-xs text-slate-400">
                    Belum ada konsultasi pasien untuk {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}.
                </td>
            </tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection