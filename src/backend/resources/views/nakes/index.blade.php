@extends('nakes.layout')
@section('content')
<h1 class="text-2xl font-bold mb-1">Daftar Konsultasi</h1>
<p class="text-sm text-slate-500 mb-4">Konsultasi pasien yang ditujukan kepada Anda.</p>

<div class="bg-white border border-orange-100 rounded-2xl overflow-x-auto">
    <table class="w-full text-sm text-left">
        <thead class="bg-orange-50/70 text-xs text-slate-500">
            <tr>
                <th class="p-3">Pasien</th>
                <th class="p-3">Poli</th>
                <th class="p-3">Keluhan</th>
                <th class="p-3">Kategori SVM</th>
                <th class="p-3">Status</th>
                <th class="p-3"></th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-100">
        @forelse($konsultasis as $k)
            <tr class="align-top">
                <td class="p-3 font-semibold">{{ $k->user->name ?? 'Pasien' }}<div class="text-xs font-normal text-slate-400">{{ $k->created_at->format('d M Y H:i') }}</div></td>
                <td class="p-3">{{ $k->poli }}</td>
                <td class="p-3 text-xs max-w-xs">{{ \Illuminate\Support\Str::limit($k->keluhan, 80) }}</td>
                <td class="p-3 text-xs">{{ $k->kategori_keluhan ?? 'Belum diklasifikasi' }}</td>
                <td class="p-3"><span class="px-2 py-1 rounded-full text-xs font-bold bg-orange-50 text-orange-700">{{ $k->status }}</span></td>
                <td class="p-3"><a href="{{ route('nakes.show', $k->id_konsultasi) }}" class="text-orange-600 font-semibold text-xs">Buka</a></td>
            </tr>
        @empty
            <tr><td colspan="6" class="p-6 text-center text-slate-400">Belum ada konsultasi masuk.</td></tr>
        @endforelse
        </tbody>
    </table>
</div>
@endsection