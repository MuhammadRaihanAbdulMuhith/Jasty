@extends('layouts.dokter')

@if($mode === 'aktif')
    @push('head')
        <meta http-equiv="refresh" content="15">
    @endpush
@endif

@section('content')
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">{{ $mode === 'aktif' ? 'Konsultasi Masuk' : 'Riwayat Konsultasi' }}</h1>
    <p class="text-sm text-slate-500">{{ $dokter->nama_dokter }} • {{ $dokter->poli->nama_poli ?? '-' }}
        @if($mode === 'aktif') • halaman diperbarui otomatis tiap 15 detik @endif</p>
</div>

<div class="grid grid-cols-3 gap-3 mb-6">
    <div class="bg-white border border-orange-100 rounded-2xl p-4"><div class="text-xs text-slate-500">Menunggu</div><div class="text-2xl font-extrabold text-orange-500">{{ $stats['menunggu'] }}</div></div>
    <div class="bg-white border border-orange-100 rounded-2xl p-4"><div class="text-xs text-slate-500">Diproses</div><div class="text-2xl font-extrabold text-blue-600">{{ $stats['diproses'] }}</div></div>
    <div class="bg-white border border-orange-100 rounded-2xl p-4"><div class="text-xs text-slate-500">Selesai</div><div class="text-2xl font-extrabold text-emerald-600">{{ $stats['selesai'] }}</div></div>
</div>

<form method="GET" class="mb-4 flex gap-2">
    <input name="search" value="{{ request('search') }}" placeholder="Cari nama pasien atau isi keluhan"
           class="flex-1 px-3.5 py-2.5 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300">
    <button class="px-4 py-2.5 bg-orange-500 text-white text-sm font-bold rounded-xl">Cari</button>
</form>

<div class="space-y-3">
@forelse($konsultasis as $k)
    @php
        $warna = match($k->status_konsultasi) {
            'Menunggu' => 'bg-orange-50 text-orange-600',
            'Diproses' => 'bg-blue-50 text-blue-600',
            default => 'bg-emerald-50 text-emerald-700',
        };
    @endphp
    <a href="{{ route('dokter.show', $k->id_konsultasi) }}" class="block bg-white border border-orange-100 hover:border-orange-300 rounded-2xl p-4 transition">
        <div class="flex flex-wrap items-center justify-between gap-2">
            <div class="font-bold">{{ $k->user->name ?? 'Pasien' }}</div>
            <div class="flex items-center gap-2">
                @if($k->belum_dibaca > 0)
                    <span class="px-2 py-0.5 rounded-full text-[11px] font-bold bg-red-500 text-white">{{ $k->belum_dibaca }} pesan baru</span>
                @endif
                <span class="px-2.5 py-1 rounded-full text-xs font-bold {{ $warna }}">{{ $k->status_konsultasi }}</span>
            </div>
        </div>
        <div class="text-sm text-slate-600 mt-1.5">{{ \Illuminate\Support\Str::limit($k->keluhan, 140) }}</div>
        <div class="text-xs text-slate-400 mt-2 flex flex-wrap gap-3">
            <span>{{ $k->created_at->copy()->timezone('Asia/Jakarta')->format('d M Y H.i') }}</span>
            <span>Kategori keluhan: {{ $k->kategori_keluhan ?? 'belum tersedia' }}</span>
        </div>
    </a>
@empty
    <div class="bg-white border border-dashed border-orange-200 rounded-2xl p-10 text-center text-slate-400">Belum ada konsultasi.</div>
@endforelse
</div>
@endsection