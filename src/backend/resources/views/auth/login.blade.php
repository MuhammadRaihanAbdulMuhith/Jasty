<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Masuk — JASTY</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-[#FFFDF9] min-h-screen flex items-center justify-center p-4 font-sans antialiased">
<div class="w-full max-w-md bg-white border border-orange-100 rounded-3xl shadow-sm p-8">
    <div class="flex items-center gap-2.5 mb-6">
        <div class="w-10 h-10 rounded-xl bg-orange-500 text-white flex items-center justify-center font-bold text-2xl">+</div>
        <span class="text-2xl font-extrabold text-orange-500 tracking-tight">JASTY</span>
    </div>
    <h1 class="text-xl font-bold text-slate-900">Masuk ke Portal</h1>
    <p class="text-sm text-slate-500 mb-6">Untuk Dokter dan Petugas layanan kesehatan Kota Jambi. Pasien masuk melalui aplikasi mobile.</p>

    @if($errors->any())
        <div class="mb-4 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm">{{ $errors->first() }}</div>
    @endif

    <form method="POST" action="{{ route('login.submit') }}" class="space-y-4">
        @csrf
        <div>
            <label class="text-xs font-semibold text-slate-600">Email</label>
            <input type="email" name="email" value="{{ old('email') }}" required autofocus
                   class="mt-1 w-full px-3.5 py-2.5 rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300">
        </div>
        <div>
            <label class="text-xs font-semibold text-slate-600">Kata sandi</label>
            <input type="password" name="password" required
                   class="mt-1 w-full px-3.5 py-2.5 rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300">
        </div>
        <button class="w-full py-2.5 rounded-xl bg-orange-500 hover:bg-orange-600 text-white font-bold">Masuk</button>
    </form>
</div>
</body>
</html>