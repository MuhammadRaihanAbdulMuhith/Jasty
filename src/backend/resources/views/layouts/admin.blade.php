<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JASTY — Portal Petugas {{ $activePuskesmas ?? 'Puskesmas Putri Ayu' }}</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-[#FFFDF9] text-slate-800 font-sans antialiased">
<div class="min-h-screen flex flex-col md:flex-row">
    <!-- SIDEBAR -->
    <aside class="w-full md:w-64 bg-white border-b md:border-b-0 md:border-r border-orange-100 flex flex-col justify-between p-5">
        <div>
            <div class="flex items-center gap-2.5 mb-6">
                <div class="w-9 h-9 rounded-xl bg-orange-500 text-white flex items-center justify-center font-bold text-xl">+</div>
                <span class="text-xl font-extrabold text-orange-500 tracking-tight">JASTY</span>
            </div>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Portal Petugas</div>
            <form method="GET" action="{{ url()->current() }}" class="bg-[#FFF7ED] border border-orange-100 rounded-xl p-3.5 mb-6">
                <label for="sidebar-puskesmas" class="block text-xs text-slate-500 mb-1.5">Pilih Admin Puskesmas</label>
                <select id="sidebar-puskesmas" name="puskesmas" onchange="this.form.submit()" class="w-full px-2.5 py-2 text-xs font-bold text-slate-900 bg-white border border-orange-200 rounded-lg focus:outline-none focus:ring-2 focus:ring-orange-400">
                    @foreach($puskesmasList ?? ['Puskesmas Putri Ayu', 'Puskesmas Pakuan Baru', 'Puskesmas Talang Bakung'] as $puskesmasItem)
                        <option value="{{ $puskesmasItem }}" {{ ($activePuskesmas ?? 'Puskesmas Putri Ayu') === $puskesmasItem ? 'selected' : '' }}>
                            {{ $puskesmasItem }}
                        </option>
                    @endforeach
                </select>
            </form>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Menu Utama</div>
            <nav class="space-y-1 mb-6">
                <a href="{{ route('admin.dashboard', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.dashboard') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Dashboard & Antrean
                </a>
                <a href="{{ route('admin.pasien', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.pasien') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Data Pasien
                </a>
                <a href="{{ route('admin.konsultasi', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.konsultasi') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Konsultasi Dokter
                </a>
            </nav>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Kelola Konsultasi Online</div>
            <nav class="space-y-1 mb-6">
                <a href="{{ route('admin.poli', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.poli*') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Data Poli
                </a>
                <a href="{{ route('admin.dokter', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.dokter*') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Data Dokter
                </a>
                <a href="{{ route('admin.jadwal', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.jadwal*') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Jadwal Praktik
                </a>
            </nav>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Administrasi</div>
            <nav class="space-y-1">
                <a href="{{ route('admin.knowledge', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.knowledge') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Knowledge Base
                </a>
                <a href="{{ route('admin.chat_logs', ['puskesmas' => $activePuskesmas ?? 'Puskesmas Putri Ayu']) }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.chat_logs') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Riwayat Percakapan
                </a>
            </nav>
        </div>

        <div class="pt-4 mt-6 border-t border-orange-100">
            <div class="font-bold text-sm text-slate-800">{{ auth()->user()->name ?? 'Petugas loket' }}</div>
            <div class="text-xs text-slate-500 mb-3">Admin • {{ str_replace('Puskesmas ', '', $activePuskesmas ?? 'Puskesmas Putri Ayu') }}</div>
            @if(Route::has('logout'))
                <form method="POST" action="{{ route('logout') }}">
                    @csrf
                    <button type="submit" class="w-full text-sm font-semibold text-orange-600 border border-orange-200 rounded-xl py-2 hover:bg-orange-50">
                        Keluar
                    </button>
                </form>
            @endif
        </div>
    </aside>

    <!-- MAIN CONTENT -->
    <main class="flex-1 p-4 md:p-8 overflow-y-auto">
        @if(session('success'))
            <div class="mb-5 p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm font-medium">
                {{ session('success') }}
            </div>
        @endif
        @if($errors->any())
            <div class="mb-5 p-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm font-medium">
                {{ $errors->first() }}
            </div>
        @endif
        @yield('content')
    </main>
</div>
</body>
</html>