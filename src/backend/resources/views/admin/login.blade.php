<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login Portal Petugas — JASTY</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="min-h-screen bg-[#FFF7ED] flex items-center justify-center p-4 font-sans text-slate-800">
    <div class="w-full max-w-md bg-white rounded-2xl shadow-sm border border-orange-100 p-8">
        <div class="flex items-center justify-center gap-3 mb-6">
            <div class="w-10 h-10 rounded-xl bg-[#F97316] text-white flex items-center justify-center font-bold text-xl">+</div>
            <div>
                <h1 class="text-xl font-extrabold text-[#F97316] tracking-tight">JASTY</h1>
                <p class="text-xs text-slate-500">Portal Petugas Puskesmas Kota Jambi</p>
            </div>
        </div>

        <h2 class="text-lg font-bold text-slate-900 mb-1">Masuk ke Dashboard Admin</h2>
        <p class="text-sm text-slate-500 mb-6">Kelola Knowledge Base, antrean, dan log percakapan pasien.</p>

        @if (session('error'))
            <div id="alert-error" class="mb-4 p-3 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm">
                {{ session('error') }}
            </div>
        @endif

        @if (session('success'))
            <div id="alert-success" class="mb-4 p-3 rounded-xl bg-green-50 border border-green-200 text-green-700 text-sm">
                {{ session('success') }}
            </div>
        @endif

        <form method="POST" action="{{ route('admin.login.submit') }}" class="space-y-4">
            @csrf
            <div>
                <label for="email" class="block text-sm font-medium text-slate-700 mb-1">Email Petugas</label>
                <input
                    type="email"
                    id="email"
                    name="email"
                    value="{{ old('email') }}"
                    placeholder="admin@puskesmas.go.id"
                    required
                    class="w-full px-4 py-2.5 rounded-xl border border-orange-200 bg-[#FFF7ED]/50 focus:outline-none focus:ring-2 focus:ring-[#F97316] text-sm"
                >
            </div>

            <div>
                <label for="password" class="block text-sm font-medium text-slate-700 mb-1">Kata Sandi</label>
                <input
                    type="password"
                    id="password"
                    name="password"
                    placeholder="Masukkan kata sandi"
                    required
                    class="w-full px-4 py-2.5 rounded-xl border border-orange-200 bg-[#FFF7ED]/50 focus:outline-none focus:ring-2 focus:ring-[#F97316] text-sm"
                >
            </div>

            <button
                type="submit"
                id="btn-login"
                class="w-full py-2.5 px-4 rounded-xl bg-[#F97316] hover:bg-orange-600 text-white font-semibold text-sm transition cursor-pointer"
            >
                Masuk ke Dashboard
            </button>
        </form>
    </div>
</body>
</html>