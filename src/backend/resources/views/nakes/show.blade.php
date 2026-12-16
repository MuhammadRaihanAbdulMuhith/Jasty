@extends('nakes.layout')
@section('content')
<a href="{{ route('nakes.index') }}" class="text-sm text-orange-600">&larr; Daftar konsultasi</a>

<div class="mt-3 bg-white border border-orange-100 rounded-2xl p-5 space-y-3">
    <div class="flex items-start justify-between">
        <div>
            <div class="font-bold text-lg">{{ $k->user->name ?? 'Pasien' }}</div>
            <div class="text-xs text-slate-500">{{ $k->poli }} • {{ $k->nama_dokter }}</div>
        </div>
        <span class="px-2.5 py-1 rounded-full text-xs font-bold bg-orange-50 text-orange-700">{{ $k->status }}</span>
    </div>
    <div>
        <div class="text-xs font-semibold text-slate-500">Keluhan awal</div>
        <p class="text-sm">{{ $k->keluhan }}</p>
    </div>
    <div class="rounded-xl bg-orange-50 border border-orange-200 p-3">
        <div class="text-xs font-semibold text-orange-700">Kemungkinan kategori keluhan (hasil SVM)</div>
        <div class="font-bold">{{ $k->kategori_keluhan ?? 'Belum diklasifikasi' }}</div>
        <div class="text-[11px] text-slate-500">Informasi pendukung, bukan diagnosis medis.</div>
    </div>
</div>

<div class="mt-4 bg-white border border-orange-100 rounded-2xl p-5">
    <div class="space-y-3 mb-4">
        @forelse($pesan as $p)
            <div class="flex {{ $p->peran === 'nakes' ? 'justify-end' : 'justify-start' }}">
                <div class="max-w-[75%] px-3 py-2 rounded-2xl text-sm {{ $p->peran === 'nakes' ? 'bg-orange-100' : 'bg-slate-100' }}">
                    <div class="whitespace-pre-line">{{ $p->isi_pesan }}</div>
                    <div class="text-[10px] text-slate-400 text-right mt-1">{{ $p->created_at->format('H:i') }}</div>
                </div>
            </div>
        @empty
            <p class="text-center text-sm text-slate-400">Belum ada pesan.</p>
        @endforelse
    </div>

    @if($k->status !== 'Selesai')
        <form method="POST" action="{{ route('nakes.kirim', $k->id_konsultasi) }}" class="space-y-2">
            @csrf
            <select name="arahan" class="w-full p-2 text-xs rounded-xl border border-orange-200">
                <option value="">Tanpa arahan khusus</option>
                <option>Pemeriksaan langsung</option>
                <option>Rujukan</option>
                <option>Tanpa tindak lanjut</option>
            </select>
            <textarea name="isi_pesan" rows="2" placeholder="Tulis tanggapan..." class="w-full p-2 text-sm rounded-xl border border-orange-200" required></textarea>
            @error('isi_pesan')<div class="text-xs text-red-600">{{ $message }}</div>@enderror
            <button class="px-4 py-2 bg-orange-500 text-white text-sm font-semibold rounded-xl">Kirim</button>
        </form>
        <form method="POST" action="{{ route('nakes.selesai', $k->id_konsultasi) }}" class="mt-3" onsubmit="return confirm('Akhiri konsultasi ini?')">
            @csrf @method('PATCH')
            <button class="px-4 py-2 border border-orange-300 text-orange-700 text-sm font-semibold rounded-xl">Akhiri Konsultasi</button>
        </form>
    @else
        <p class="text-sm text-slate-500 text-center">Konsultasi telah diselesaikan.</p>
    @endif
</div>
@endsection