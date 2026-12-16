@extends('nakes.layout')
@section('content')
<div class="max-w-sm mx-auto mt-16 bg-white border border-orange-100 rounded-2xl p-6">
    <h1 class="text-xl font-bold mb-1">Masuk Tenaga Kesehatan</h1>
    <p class="text-sm text-slate-500 mb-4">Gunakan akun tenaga kesehatan JASTY.</p>
    <form method="POST" action="{{ route('nakes.login.submit') }}" class="space-y-3">
        @csrf
        <input type="email" name="email" value="{{ old('email') }}" placeholder="Email" class="w-full p-2.5 rounded-xl border border-orange-200 text-sm" required>
        <input type="password" name="password" placeholder="Password" class="w-full p-2.5 rounded-xl border border-orange-200 text-sm" required>
        @error('email')<div class="text-xs text-red-600">{{ $message }}</div>@enderror
        <button class="w-full py-2.5 bg-orange-500 text-white font-semibold rounded-xl text-sm">Masuk</button>
    </form>
</div>
@endsection