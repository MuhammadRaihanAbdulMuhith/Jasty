@extends('layouts.admin')
@section('content')
<div class="flex justify-between items-center mb-6">
    <div>
        <h1 class="text-2xl font-bold text-slate-900">Log Riwayat Percakapan</h1>
        <p class="text-sm text-slate-500">Pemantauan pertanyaan pasien (SUCCESS & FALLBACK) pada <span class="font-semibold text-orange-600">{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</span>.</p>
    </div>
    <form method="GET" class="flex gap-2">
        <input type="hidden" name="puskesmas" value="{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}">
        <select name="status" onchange="this.form.submit()" class="px-3.5 py-2 text-xs rounded-xl border border-orange-200 bg-white">
            <option value="Semua">Semua Status</option>
            <option value="SUCCESS" {{ request('status') === 'SUCCESS' ? 'selected' : '' }}>SUCCESS</option>
            <option value="FALLBACK" {{ request('status') === 'FALLBACK' ? 'selected' : '' }}>FALLBACK</option>
        </select>
    </form>
</div>

<div class="bg-white p-6 rounded-2xl border border-orange-100">
    <table class="w-full text-left text-sm">
        <thead>
            <tr class="text-xs text-slate-400 border-b border-orange-100">
                <th class="py-3">Waktu</th>
                <th>Pasien</th>
                <th>Pertanyaan Pasien</th>
                <th>Intent</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-50">
            @forelse($logs as $log)
            <tr>
                <td class="py-3 text-xs text-slate-500">{{ $log->created_at->format('d M Y H:i') }}</td>
                <td class="font-semibold">{{ $log->user->name }}</td>
                <td>{{ $log->pesan_pengguna }}</td>
                <td><span class="px-2 py-0.5 rounded bg-slate-100 text-xs font-mono">{{ $log->intent_terdeteksi }}</span></td>
                <td>
                    <span class="px-2.5 py-1 rounded-full text-xs font-bold {{ $log->status_respon === 'SUCCESS' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-100 text-amber-800' }}">
                        {{ $log->status_respon }}
                    </span>
                </td>
            </tr>
            @empty
            <tr>
                <td colspan="5" class="py-8 text-center text-xs text-slate-400">
                    Belum ada riwayat percakapan pasien untuk {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}.
                </td>
            </tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection