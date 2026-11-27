@extends('layouts.admin')
@section('content')
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Kelola Knowledge Base</h1>
    <p class="text-sm text-slate-500">Kelola informasi resmi yang digunakan asisten JASTY untuk menjawab pertanyaan pasien di aplikasi mobile.</p>
</div>

<!-- FORM TAMBAH KNOWLEDGE BASE -->
<div class="bg-white p-6 rounded-2xl border border-orange-100 mb-6">
    <h2 class="font-bold text-sm mb-3 text-orange-600">+ Tambah Topik Baru</h2>
    <form method="POST" action="{{ route('admin.knowledge.store') }}" class="grid grid-cols-2 gap-4">
        @csrf
        <input type="text" name="kode_intent" placeholder="Kode Intent (misal: INT-007)" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="nama_layanan" placeholder="Nama Topik Layanan" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="deskripsi_singkat" placeholder="Deskripsi singkat (tampil di kartu mobile)" class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="keywords" placeholder="Kata kunci pemisah koma (misal: obat,apotek,resep)" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <textarea name="teks_jawaban" rows="3" placeholder="Teks jawaban resmi terverifikasi..." required class="col-span-2 px-3.5 py-2 text-sm rounded-xl border border-orange-200"></textarea>
        <div class="col-span-2 text-right">
            <button class="px-5 py-2.5 bg-orange-500 text-white text-sm font-bold rounded-xl">Simpan Knowledge Base</button>
        </div>
    </form>
</div>

<!-- DAFTAR KNOWLEDGE BASE -->
<div class="bg-white p-6 rounded-2xl border border-orange-100 overflow-x-auto">
    <table class="w-full text-left text-sm border-collapse border border-orange-200">
        <thead>
            <tr class="bg-orange-50/70 text-xs text-slate-500 border-b border-orange-200">
                <th class="py-3 px-4 border-r border-orange-200">Kode</th>
                <th class="py-3 px-4 border-r border-orange-200">Topik Layanan</th>
                <th class="py-3 px-4 border-r border-orange-200">Kata Kunci</th>
                <th class="py-3 px-4 border-r border-orange-200">Teks Jawaban</th>
                <th class="py-3 px-4 text-right">Aksi</th>
            </tr>
        </thead>
        <tbody class="divide-y divide-orange-200">
            @foreach($intents as $item)
            <tr class="align-top">
                <td class="py-3.5 px-4 border-r border-orange-200 whitespace-nowrap"><span class="px-2.5 py-1 rounded-full bg-orange-100 text-orange-700 text-xs font-bold">{{ $item->kode_intent }}</span></td>
                <td class="py-3.5 px-4 border-r border-orange-200 font-semibold">{{ $item->nama_layanan }}</td>
                <td class="py-3.5 px-4 border-r border-orange-200 text-xs text-slate-500">{{ $item->keywords }}</td>
                <td class="py-3.5 px-4 border-r border-orange-200 text-xs text-slate-600 max-w-md whitespace-pre-line">{{ $item->response?->teks_jawaban }}</td>
                <td class="py-3.5 px-4 text-right whitespace-nowrap">
                    <form method="POST" action="{{ route('admin.knowledge.destroy', $item->id_intent) }}" onsubmit="return confirm('Hapus topik ini?')">
                        @csrf @method('DELETE')
                        <button class="px-3 py-1 rounded-lg bg-red-50 text-red-600 text-xs font-semibold">Hapus</button>
                    </form>
                </td>
            </tr>
            @endforeach
        </tbody>
    </table>
</div>
@endsection