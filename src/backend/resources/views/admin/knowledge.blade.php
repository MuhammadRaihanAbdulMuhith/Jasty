@extends('layouts.admin')
@section('content')
<div class="mb-6">
    <h1 class="text-2xl font-bold text-slate-900">Kelola Knowledge Base</h1>
    <p class="text-sm text-slate-500">Kelola informasi resmi yang digunakan asisten JASTY untuk menjawab pertanyaan pasien di aplikasi mobile.</p>
</div>

@if ($errors->any())
    <div id="server-validation-error" class="mb-5 p-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm">
        <div class="font-bold mb-1">Gagal menyimpan data Knowledge Base:</div>
        <ul class="list-disc list-inside space-y-0.5">
            @foreach ($errors->all() as $error)
                <li>{{ $error }}</li>
            @endforeach
        </ul>
    </div>
@endif

<div id="alert-validation-error" class="hidden mb-5 p-4 rounded-xl bg-red-50 border border-red-200 text-red-700 text-sm font-medium"></div>

<!-- FORM TAMBAH KNOWLEDGE BASE -->
<div class="bg-white p-6 rounded-2xl border border-orange-100 mb-6">
    <h2 class="font-bold text-sm mb-3 text-orange-600">+ Tambah Topik Baru</h2>
    <form method="POST" action="{{ route('admin.knowledge.store') }}" onsubmit="return validateKnowledgeForm(this)" novalidate class="grid grid-cols-2 gap-4">
        @csrf
        <input type="text" name="kode_intent" value="{{ old('kode_intent') }}" placeholder="Kode Intent (misal: INT-007)" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="nama_layanan" value="{{ old('nama_layanan') }}" placeholder="Nama Topik Layanan" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="deskripsi_singkat" value="{{ old('deskripsi_singkat') }}" placeholder="Deskripsi singkat (tampil di kartu mobile)" class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <input type="text" name="keywords" value="{{ old('keywords') }}" placeholder="Kata kunci pemisah koma (misal: obat,apotek,resep)" required class="px-3.5 py-2 text-sm rounded-xl border border-orange-200">
        <textarea name="teks_jawaban" rows="3" placeholder="Teks jawaban resmi terverifikasi..." required class="col-span-2 px-3.5 py-2 text-sm rounded-xl border border-orange-200">{{ old('teks_jawaban') }}</textarea>
        <div class="col-span-2 text-right">
            <button type="submit" class="px-5 py-2.5 bg-orange-500 text-white text-sm font-bold rounded-xl">Simpan Knowledge Base</button>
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
                    <form method="POST" action="{{ route('admin.knowledge.destroy', $item->id_intent) }}" onsubmit="return confirm('Apakah Anda yakin ingin menghapus topik {{ $item->kode_intent }} ({{ addslashes($item->nama_layanan) }})?')">
                        @csrf @method('DELETE')
                        <button type="submit" class="px-3 py-1 rounded-lg bg-red-50 text-red-600 text-xs font-semibold">Hapus</button>
                    </form>
                </td>
            </tr>
            @endforeach
        </tbody>
    </table>
</div>

<script>
function validateKnowledgeForm(form) {
    const alertBox = document.getElementById('alert-validation-error');
    const wajib = [
        { name: 'kode_intent', label: 'Kode Intent' },
        { name: 'nama_layanan', label: 'Nama Topik Layanan' },
        { name: 'keywords', label: 'Kata Kunci' },
        { name: 'teks_jawaban', label: 'Teks Jawaban' }
    ];

    const kosong = [];
    wajib.forEach(field => {
        const el = form.querySelector(`[name="${field.name}"]`);
        if (el && el.value.trim() === '') {
            kosong.push(field.label);
            el.classList.add('border-red-500');
        } else if (el) {
            el.classList.remove('border-red-500');
        }
    });

    if (kosong.length > 0) {
        alertBox.textContent = 'Validasi Gagal: Kolom berikut wajib diisi dan tidak boleh kosong — ' + kosong.join(', ') + '.';
        alertBox.classList.remove('hidden');
        return false;
    }

    alertBox.classList.add('hidden');
    return true;
}
</script>
@endsection