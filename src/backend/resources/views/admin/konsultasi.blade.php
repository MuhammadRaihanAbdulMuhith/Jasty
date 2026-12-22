@extends('layouts.admin')

@section('content')
<div class="flex flex-wrap justify-between items-center gap-4 mb-6">
    <div>
        <h1 class="text-2xl font-bold text-slate-900">Konsultasi Dokter</h1>
        <p class="text-sm text-slate-500">
            Kelola keluhan pasien dan tanggapan dokter pada
            <span class="font-semibold text-orange-600">{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</span>.
        </p>
    </div>
    <span class="px-4 py-1.5 rounded-full bg-orange-50 text-orange-700 text-xs font-semibold border border-orange-200">
        {{ count($konsultasis ?? []) }} konsultasi
    </span>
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
            @forelse($konsultasis ?? [] as $k)
                @php
                    $konsultasiId = $k->id_konsultasi ?? ($k->id ?? null);
                    $namaPasien = $k->pasien->name ?? ($k->user->name ?? ($k->nama_pasien ?? 'Pasien'));
                    $tanggalBuat = !empty($k->created_at)
                        ? (\Carbon\Carbon::parse($k->created_at)->format('d M Y H:i'))
                        : '-';
                    $statusText = trim($k->status ?? 'Menunggu');
                    $statusLower = strtolower($statusText);

                    if (in_array($statusLower, ['selesai', 'dibalas', 'dijawab'])) {
                        $statusBadge = 'bg-emerald-50 text-emerald-700 border border-emerald-200';
                    } elseif (in_array($statusLower, ['batal', 'dibatalkan', 'ditolak'])) {
                        $statusBadge = 'bg-red-100 text-red-700 border border-red-200';
                    } else {
                        $statusBadge = 'bg-orange-100 text-orange-700 border border-orange-200';
                    }
                @endphp
                <tr class="align-top hover:bg-orange-50/30">
                    <td class="py-3.5 px-4 border-r border-orange-200">
                        <div class="font-semibold text-slate-900">{{ $namaPasien }}</div>
                        <div class="text-xs text-slate-400">{{ $tanggalBuat }}</div>
                    </td>
                    <td class="py-3.5 px-4 border-r border-orange-200">
                        <div class="font-semibold text-orange-600">{{ $k->poli ?? '-' }}</div>
                        <div class="text-xs text-slate-500">{{ $k->nama_dokter ?? ($k->dokter ?? '-') }}</div>
                    </td>
                    <td class="py-3.5 px-4 border-r border-orange-200 text-xs text-slate-700 max-w-xs">
                        {{ $k->keluhan ?? '-' }}
                    </td>
                    <td class="py-3.5 px-4 border-r border-orange-200">
                        @if($konsultasiId && Route::has('admin.konsultasi.balas'))
                            <form method="POST" action="{{ route('admin.konsultasi.balas', $konsultasiId) }}" class="space-y-2">
                                @csrf
                                @method('PATCH')
                                <input type="hidden" name="puskesmas" value="{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}">
                                <textarea
                                    name="tanggapan_dokter"
                                    rows="2"
                                    placeholder="Tulis tanggapan dokter..."
                                    class="w-full p-2 text-xs rounded-xl border border-orange-200 bg-[#FFFDF9] focus:outline-none focus:ring-2 focus:ring-orange-400"
                                >{{ old('tanggapan_dokter', $k->tanggapan_dokter ?? ($k->balasan_dokter ?? '')) }}</textarea>
                                <button type="submit" class="px-3 py-1.5 bg-orange-500 hover:bg-orange-600 text-white text-xs font-semibold rounded-lg">
                                    Perbarui Balasan
                                </button>
                            </form>
                        @else
                            <div class="text-xs text-slate-700">
                                {{ $k->tanggapan_dokter ?? ($k->balasan_dokter ?? 'Belum ada tanggapan.') }}
                            </div>
                        @endif
                    </td>
                    <td class="py-3.5 px-4 text-center whitespace-nowrap">
                        <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-bold {{ $statusBadge }}">
                            {{ $statusText }}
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