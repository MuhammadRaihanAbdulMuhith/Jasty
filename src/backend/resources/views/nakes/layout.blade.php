<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>JASTY - Tenaga Kesehatan</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-[#FFFDF9] text-slate-800 min-h-screen">
@auth
<header class="bg-white border-b border-orange-100">
    <div class="max-w-4xl mx-auto px-6 py-3 flex items-center justify-between">
        <a href="{{ route('nakes.index') }}" class="font-extrabold text-orange-500 text-lg">JASTY <span class="text-slate-500 text-sm font-semibold">Tenaga Kesehatan</span></a>
        <form method="POST" action="{{ route('nakes.logout') }}" class="flex items-center gap-3">
            @csrf
            <span class="text-sm text-slate-500">{{ auth()->user()->name }}</span>
            <button class="px-3 py-1.5 text-xs font-semibold border border-orange-200 rounded-lg text-orange-600">Keluar</button>
        </form>
    </div>
</header>
@endauth
<main class="max-w-4xl mx-auto p-6">
    @if(session('success'))
        <div class="mb-4 p-3 rounded-xl bg-emerald-50 text-emerald-700 text-sm">{{ session('success') }}</div>
    @endif
    @yield('content')
</main>
</body>
</html>