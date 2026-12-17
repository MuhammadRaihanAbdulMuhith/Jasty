<?php

namespace App\Services;

class KlasifikasiKeluhanService
{
    /**
     * Mengklasifikasikan JENIS KELUHAN (bukan diagnosis).
     * Kembalian: ['kategori' => string|null, 'skor' => float|null]
     *
     * TAHAP SEKARANG: model SVM belum dipasang, jadi mengembalikan null.
     * Nanti isi fungsi ini dengan pemanggilan model SVM (lihat Langkah 9).
     */
    public function klasifikasi(string $teks): array
    {
        return ['kategori' => null, 'skor' => null];
    }
}