<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JASTY — Portal Petugas Puskesmas Putri Ayu</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-[#FFFDF9] text-slate-800 font-sans antialiased">
<div class="min-h-screen flex">
    <!-- SIDEBAR -->
    <aside class="w-64 bg-white border-r border-orange-100 flex flex-col justify-between p-5">
        <div>
            <div class="flex items-center gap-2.5 mb-6">
                <div class="w-9 h-9 rounded-xl bg-orange-500 text-white flex items-center justify-center font-bold text-xl">+</div>
                <span class="text-xl font-extrabold text-orange-500 tracking-tight">JASTY</span>
            </div>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Portal Petugas</div>
            <div class="bg-[#FFF7ED] border border-orange-100 rounded-xl p-3.5 mb-6">
                <div class="text-xs text-slate-500">Puskesmas</div>
                <div class="font-bold text-slate-900">Putri Ayu</div>
            </div>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Menu Utama</div>
            <nav class="space-y-1 mb-6">
                <a href="{{ route('admin.dashboard') }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.dashboard') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Dashboard & Antrean
                </a>
                <a href="{{ route('admin.pasien') }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.pasien') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Data Pasien
                </a>
                <a href="{{ route('admin.konsultasi') }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.konsultasi') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Konsultasi Dokter
                </a>
            </nav>

            <div class="text-[11px] font-bold text-slate-400 uppercase tracking-wider mb-2">Administrasi</div>
            <nav class="space-y-1">
                <a href="{{ route('admin.knowledge') }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.knowledge') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Knowledge Base
                </a>
                <a href="{{ route('admin.chat_logs') }}" class="flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-semibold {{ request()->routeIs('admin.chat_logs') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">
                    <span></span> Riwayat Percakapan
                </a>
            </nav>
        </div>

        <div class="pt-4 border-t border-orange-100 space-y-3">
            <div>
                <div class="font-bold text-sm text-slate-800">{{ auth()->user()->name ?? 'Petugas loket' }}</div>
                <div class="text-xs text-slate-500">Admin • Putri Ayu</div>
            </div>

            <form method="POST" action="{{ route('admin.logout') }}">
                @csrf
                <button
                    type="submit"
                    id="btn-logout"
                    class="w-full flex items-center justify-center gap-2 px-3.5 py-2 rounded-xl text-xs font-bold text-red-600 bg-red-50 hover:bg-red-100 border border-red-200/70 transition cursor-pointer"
                >
                    Keluar (Logout)
                </button>
            </form>
        </div>
    </aside>

    <!-- MAIN CONTENT -->
    <main class="flex-1 p-8 overflow-y-auto">
        @if(session('success'))
            <div class="mb-5 p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm font-medium">
                {{ session('success') }}
            </div>
        @endif
        @yield('content')
    </main>
</div>
</body>
</html>