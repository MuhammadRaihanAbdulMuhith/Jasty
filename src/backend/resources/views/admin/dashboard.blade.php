@extends('layouts.admin')
@section('content')
<div class="flex flex-wrap justify-between items-center gap-4 mb-6">
    <div>
        <h1 class="text-2xl font-bold text-slate-900">Dashboard antrean</h1>
        <p class="text-sm text-slate-500">Pantau antrean dan verifikasi kehadiran pasien hari ini — <span class="font-semibold text-orange-600">{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</span>.</p>
    </div>
    <div class="flex items-center gap-3">
        <form method="GET" action="{{ route('admin.dashboard') }}">
            <select name="puskesmas" aria-label="Pilih Admin Puskesmas" onchange="this.form.submit()" class="px-3.5 py-2 rounded-xl border border-orange-200 bg-white text-xs font-bold text-slate-800 focus:outline-none focus:ring-2 focus:ring-orange-400">
                @foreach($puskesmasList ?? ['Puskesmas Putri Ayu', 'Puskesmas Pakuan Baru', 'Puskesmas Talang Bakung'] as $puskesmasItem)
                    <option value="{{ $puskesmasItem }}" {{ ($activePuskesmas ?? 'Puskesmas Putri Ayu') === $puskesmasItem ? 'selected' : '' }}>
                        {{ $puskesmasItem }}
                    </option>
                @endforeach
            </select>
        </form>
        <span class="px-4 py-1.5 rounded-full bg-emerald-50 text-emerald-700 text-xs font-semibold border border-emerald-200">Layanan dibuka</span>
    </div>
</div>

<!-- STAT CARDS -->
<div class="grid grid-cols-4 gap-4 mb-6">
    <div class="bg-white p-5 rounded-2xl border border-orange-100">
        <div class="text-xs text-slate-500 mb-1">Total pasien</div>
        <div class="text-3xl font-extrabold text-orange-500">{{ $stats['total'] }}</div>
        <div class="text-xs text-slate-400 mt-1">Seluruh pendaftaran hari ini</div>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-orange-100">
        <div class="text-xs text-slate-500 mb-1">Menunggu layanan</div>
        <div class="text-3xl font-extrabold text-orange-500">{{ $stats['menunggu'] }}</div>
        <div class="text-xs text-slate-400 mt-1">Sudah hadir, menunggu giliran</div>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-orange-100">
        <div class="text-xs text-slate-500 mb-1">Belum hadir</div>
        <div class="text-3xl font-extrabold text-orange-500">{{ $stats['belum_hadir'] }}</div>
        <div class="text-xs text-slate-400 mt-1">Perlu konfirmasi kehadiran</div>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-orange-100">
        <div class="text-xs text-slate-500 mb-1">Selesai dilayani</div>
        <div class="text-3xl font-extrabold text-emerald-600">{{ $stats['selesai'] }}</div>
        <div class="text-xs text-slate-400 mt-1">Kunjungan telah selesai</div>
    </div>
</div>

<div class="grid grid-cols-3 gap-6">
    <!-- TABEL ANTREAN -->
    <div class="col-span-2 bg-white p-6 rounded-2xl border border-orange-100">
        <div class="flex justify-between items-center mb-4">
            <div>
                <h2 class="font-bold text-lg">Daftar antrean pasien</h2>
                <p class="text-xs text-slate-400">{{ $antreans->count() }} pasien terdaftar hari ini</p>
            </div>
            <form method="GET" class="flex gap-2">
                <input type="hidden" name="puskesmas" value="{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}">
                <input type="text" name="search" value="{{ request('search') }}" placeholder="Cari nama / NIK / nomor..." class="px-3 py-2 text-xs rounded-xl border border-orange-200 bg-[#FFFDF9]">
                <button class="px-4 py-2 bg-orange-500 text-white text-xs font-semibold rounded-xl">Cari</button>
            </form>
        </div>

        <table class="w-full text-left text-sm">
            <thead>
                <tr class="text-xs text-slate-400 border-b border-orange-100">
                    <th class="py-3">Antrean</th>
                    <th>Nama pasien</th>
                    <th>Poli</th>
                    <th>Jadwal</th>
                    <th>Kehadiran</th>
                    <th class="text-right">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-orange-50">
                @forelse($antreans as $row)
                @php
                    $statusText = trim($row->status_kehadiran);
                    $statusLower = strtolower($statusText);
                    if (in_array($statusLower, ['hadir', 'selesai'])) {
                        $badgeClass = 'bg-emerald-50 text-emerald-700';
                    } elseif (in_array($statusLower, ['tidak hadir', 'batal', 'dibatalkan'])) {
                        $badgeClass = 'bg-red-100 text-red-700';
                    } else {
                        $badgeClass = 'bg-orange-100 text-orange-700';
                    }
                @endphp
                <tr class="{{ $selected && $selected->id_antrean === $row->id_antrean ? 'bg-orange-50/70' : '' }}">
                    <td class="py-3.5 font-bold text-orange-600">{{ $row->nomor_antrean }}</td>
                    <td>
                        <div class="font-semibold">{{ $row->nama_pasien ?: $row->user->name }}</div>
                        <div class="text-xs text-slate-400">{{ $row->user->nik }}</div>
                    </td>
                    <td>{{ $row->poli }}</td>
                    <td>{{ $row->jam_estimasi }}</td>
                    <td>
                        <span class="inline-flex items-center whitespace-nowrap px-2.5 py-1 rounded-full text-xs font-semibold {{ $badgeClass }}">
                            {{ $statusText }}
                        </span>
                    </td>
                    <td class="text-right">
                        <a href="{{ route('admin.dashboard', array_filter(['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu', 'selected' => $row->id_antrean, 'search' => request('search')])) }}" class="px-3 py-1.5 rounded-lg bg-orange-500 text-white text-xs font-semibold">Pilih</a>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="6" class="py-8 text-center text-xs text-slate-400">
                        Belum ada antrean pasien untuk {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}.
                    </td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>

    <!-- PANEL KONFIRMASI KEHADIRAN -->
    <div class="bg-white p-6 rounded-2xl border border-orange-100">
        <h2 class="font-bold text-lg">Konfirmasi kehadiran</h2>
        <p class="text-xs text-slate-400 mb-4">Pasien terpilih dari daftar antrean</p>

        @if($selected)
        <div class="bg-[#FFF7ED] p-4 rounded-xl mb-4">
            <div class="text-3xl font-extrabold text-orange-500">{{ $selected->nomor_antrean }}</div>
            <div class="font-bold text-slate-900 mt-1">{{ $selected->nama_pasien ?: $selected->user->name }}</div>
            <div class="text-xs text-slate-500">Poli {{ $selected->poli }} • {{ $selected->jam_estimasi }} WIB</div>
        </div>

        <div class="space-y-2 text-xs mb-6">
            <div class="flex justify-between"><span class="text-slate-400">Puskesmas</span><span class="font-semibold">{{ $selected->puskesmas }}</span></div>
            <div class="flex justify-between"><span class="text-slate-400">NIK</span><span class="font-semibold">{{ $selected->user->nik }}</span></div>
            <div class="flex justify-between"><span class="text-slate-400">Penjamin</span><span class="font-semibold">{{ $selected->penjamin }}</span></div>
            <div class="flex justify-between"><span class="text-slate-400">Status</span><span class="font-semibold">{{ $selected->status_kehadiran }}</span></div>
        </div>

        <form method="POST" action="{{ route('admin.antrean.status', $selected->id_antrean) }}" class="space-y-2">
            @csrf @method('PATCH')
            <input type="hidden" name="puskesmas" value="{{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}">
            <button name="status_kehadiran" value="Hadir" class="w-full py-2.5 rounded-xl bg-orange-500 hover:bg-orange-600 text-white text-sm font-bold">Konfirmasi hadir</button>
            <button name="status_kehadiran" value="Selesai" class="w-full py-2.5 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white text-sm font-bold">Tandai selesai dilayani</button>
            <button name="status_kehadiran" value="Tidak hadir" class="w-full py-2.5 rounded-xl bg-red-500 hover:bg-red-600 text-white text-sm font-bold">Tandai tidak hadir</button>
        </form>
        @else
        <div class="py-8 text-center text-xs text-slate-400">
            Belum ada pasien terpilih untuk {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}.
        </div>
        @endif
    </div>
</div>
@endsection