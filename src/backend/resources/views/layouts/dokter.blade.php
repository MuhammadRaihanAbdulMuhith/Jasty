<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>JASTY — Portal Dokter</title>
    <script src="https://cdn.tailwindcss.com"></script>
    @stack('head')
</head>
<body class="bg-[#FFFDF9] text-slate-800 font-sans antialiased">
<header class="bg-white border-b border-orange-100">
    <div class="max-w-6xl mx-auto px-4 py-3 flex flex-wrap items-center justify-between gap-3">
        <div class="flex items-center gap-6">
            <div class="flex items-center gap-2">
                <div class="w-9 h-9 rounded-xl bg-orange-500 text-white flex items-center justify-center font-bold text-xl">+</div>
                <div>
                    <div class="text-lg font-extrabold text-orange-500 leading-none">JASTY</div>
                    <div class="text-[11px] text-slate-400">Portal Dokter</div>
                </div>
            </div>
            <nav class="flex gap-1">
                <a href="{{ route('dokter.dashboard') }}" class="px-3.5 py-2 rounded-xl text-sm font-semibold {{ request()->routeIs('dokter.dashboard') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">Konsultasi Masuk</a>
                <a href="{{ route('dokter.riwayat') }}" class="px-3.5 py-2 rounded-xl text-sm font-semibold {{ request()->routeIs('dokter.riwayat') ? 'bg-orange-100/80 text-orange-600' : 'text-slate-600 hover:bg-orange-50' }}">Riwayat</a>
            </nav>
        </div>
        <div class="flex items-center gap-3">
            <div class="text-right">
                <div class="text-sm font-bold">{{ auth()->user()->name }}</div>
                <div class="text-xs text-slate-500">Dokter • Kota Jambi</div>
            </div>
            <form method="POST" action="{{ route('logout') }}">
                @csrf
                <button class="text-sm font-semibold text-orange-600 border border-orange-200 rounded-xl px-3 py-2 hover:bg-orange-50">Keluar</button>
            </form>
        </div>
    </div>
</header>
<main class="max-w-6xl mx-auto p-4 md:p-6">
    @if(session('success'))
        <div class="mb-5 p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm font-medium">{{ session('success') }}</div>
    @endif
    @if($errors->any())
        <div class="mb-5 p-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm font-medium">{{ $errors->first() }}</div>
    @endif
    @yield('content')
</main>
</body>
</html>