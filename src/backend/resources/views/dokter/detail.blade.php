@extends('layouts.dokter')
@section('content')
@php $selesai = $konsultasi->status_konsultasi === 'Selesai'; @endphp

<a href="{{ route('dokter.dashboard') }}" class="text-sm font-semibold text-orange-600">← Kembali ke daftar</a>

<div class="grid lg:grid-cols-5 gap-6 mt-4">
    <!-- KIRI: informasi konsultasi -->
    <div class="lg:col-span-2 space-y-5">
        <div class="bg-white border border-orange-100 rounded-2xl p-5">
            <h2 class="font-bold mb-3">Identitas Pasien</h2>
            <dl class="text-sm space-y-1.5">
                <div class="flex justify-between"><dt class="text-slate-500">Nama</dt><dd class="font-semibold">{{ $konsultasi->user->name }}</dd></div>
                <div class="flex justify-between"><dt class="text-slate-500">NIK</dt><dd>{{ $konsultasi->user->nik ?? '-' }}</dd></div>
                <div class="flex justify-between"><dt class="text-slate-500">Telepon</dt><dd>{{ $konsultasi->user->no_telepon ?? '-' }}</dd></div>
                <div class="flex justify-between"><dt class="text-slate-500">Poli</dt><dd>{{ $konsultasi->poli }}</dd></div>
                <div class="flex justify-between"><dt class="text-slate-500">Dokter</dt><dd>{{ $konsultasi->nama_dokter }}</dd></div>
            </dl>
        </div>

        <div class="bg-white border border-orange-100 rounded-2xl p-5">
            <h2 class="font-bold mb-2">Keluhan Awal</h2>
            <p class="text-sm text-slate-700 whitespace-pre-line">{{ $konsultasi->keluhan }}</p>
        </div>

        <div class="bg-orange-50/60 border border-orange-200 rounded-2xl p-5">
            <h2 class="font-bold mb-1">Hasil Klasifikasi SVM</h2>
            @if($konsultasi->kategori_keluhan)
                <div class="text-lg font-extrabold text-orange-600">{{ $konsultasi->kategori_keluhan }}</div>
                @if($konsultasi->skor_kategori !== null)
                    <div class="text-xs text-slate-500">Skor keyakinan: {{ number_format($konsultasi->skor_kategori, 2) }}</div>
                @endif
            @else
                <div class="text-sm text-slate-500">Belum tersedia (modul klasifikasi SVM belum diaktifkan).</div>
            @endif
            <p class="text-[11px] text-slate-400 mt-2">Informasi pendukung jenis keluhan. Bukan diagnosis medis.</p>
        </div>

        <div class="bg-white border border-orange-100 rounded-2xl p-5">
            <h2 class="font-bold mb-3">Perbarui Status</h2>
            <form method="POST" action="{{ route('dokter.status', $konsultasi->id_konsultasi) }}" class="flex gap-2">
                @csrf @method('PATCH')
                <select name="status_konsultasi" class="flex-1 px-3 py-2 text-sm rounded-xl border border-orange-200">
                    @foreach(['Menunggu','Diproses','Selesai'] as $s)
                        <option @selected($konsultasi->status_konsultasi === $s)>{{ $s }}</option>
                    @endforeach
                </select>
                <button class="px-4 py-2 bg-orange-500 text-white text-sm font-bold rounded-xl">Simpan</button>
            </form>
        </div>

        <div class="bg-white border border-orange-100 rounded-2xl p-5">
            <h2 class="font-bold mb-3">Tanggapan Konsultasi</h2>
            <form method="POST" action="{{ route('dokter.tanggapan', $konsultasi->id_konsultasi) }}" class="space-y-2">
                @csrf
                <textarea name="tanggapan_dokter" rows="4" required placeholder="Tulis tanggapan resmi untuk pasien…"
                          class="w-full p-3 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300">{{ $konsultasi->tanggapan_dokter }}</textarea>
                <button class="px-4 py-2 bg-orange-500 text-white text-sm font-bold rounded-xl">Kirim Tanggapan</button>
            </form>
        </div>
    </div>

    <!-- KANAN: chat -->
    <div class="lg:col-span-3">
        <div class="bg-white border border-orange-100 rounded-2xl overflow-hidden flex flex-col">
            <div class="px-5 py-3 border-b border-orange-100 flex items-center justify-between">
                <div class="font-bold">Chat dengan {{ $konsultasi->user->name }}</div>
                <span class="text-xs font-bold text-slate-500">{{ $konsultasi->status_konsultasi }}</span>
            </div>
            <div id="chat-box" class="h-[440px] overflow-y-auto bg-orange-50/40 p-4 space-y-2"></div>
            <form id="chat-form" class="p-3 border-t border-orange-100 flex gap-2">
                <textarea id="chat-input" rows="1" maxlength="2000" @disabled($selesai)
                    placeholder="{{ $selesai ? 'Konsultasi selesai. Ubah status untuk melanjutkan chat.' : 'Tulis balasan…' }}"
                    class="flex-1 px-3 py-2 text-sm rounded-xl border border-orange-200 focus:outline-none focus:ring-2 focus:ring-orange-300 resize-none"></textarea>
                <button id="chat-send" @disabled($selesai) class="px-5 bg-orange-500 text-white text-sm font-bold rounded-xl disabled:opacity-40">Kirim</button>
            </form>
        </div>
    </div>
</div>

<script>
const URL_PESAN = @json(route('dokter.pesan', $konsultasi->id_konsultasi));
const URL_KIRIM = @json(route('dokter.pesan.kirim', $konsultasi->id_konsultasi));
const CSRF = document.querySelector('meta[name="csrf-token"]').content;
const box = document.getElementById('chat-box');
const input = document.getElementById('chat-input');
let lastId = 0;

function tambah(p) {
    const mine = p.peran === 'nakes';
    const wrap = document.createElement('div');
    wrap.className = 'flex ' + (mine ? 'justify-end' : 'justify-start');
    const b = document.createElement('div');
    b.className = 'max-w-[78%] rounded-2xl px-3.5 py-2 text-sm ' + (mine ? 'bg-orange-500 text-white' : 'bg-white border border-orange-100 text-slate-800');
    const t = document.createElement('div');
    t.style.whiteSpace = 'pre-wrap';
    t.textContent = p.isi;
    const m = document.createElement('div');
    m.className = 'text-[10px] mt-1 opacity-70';
    m.textContent = p.nama + ' • ' + p.waktu;
    b.append(t, m);
    wrap.append(b);
    box.append(wrap);
}

function gabung(list) {
    let baru = false;
    list.forEach(p => {
        if (p.id_pesan > lastId) { tambah(p); lastId = p.id_pesan; baru = true; }
    });
    if (baru) box.scrollTop = box.scrollHeight;
}

async function muat() {
    try {
        const r = await fetch(URL_PESAN + '?after_id=' + lastId, { headers: { 'Accept': 'application/json' } });
        if (!r.ok) return;
        gabung((await r.json()).data);
    } catch (e) { /* abaikan, coba lagi pada polling berikutnya */ }
}

document.getElementById('chat-form').addEventListener('submit', async (e) => {
    e.preventDefault();
    const isi = input.value.trim();
    if (!isi) return;
    document.getElementById('chat-send').disabled = true;
    try {
        const r = await fetch(URL_KIRIM, {
            method: 'POST',
            headers: { 'Accept': 'application/json', 'Content-Type': 'application/json', 'X-CSRF-TOKEN': CSRF },
            body: JSON.stringify({ isi })
        });
        const j = await r.json();
        if (r.ok) { gabung([j.data]); input.value = ''; }
        else { alert(j.message || 'Gagal mengirim pesan.'); }
    } catch (err) { alert('Koneksi ke server gagal.'); }
    document.getElementById('chat-send').disabled = {{ $selesai ? 'true' : 'false' }};
});

muat();
setInterval(muat, 3000); // polling tiap 3 detik
</script>
@endsection