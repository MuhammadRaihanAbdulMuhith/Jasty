<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;
use Symfony\Component\Process\Process;

class KlasifikasiKeluhan
{
    /**
     * Mengembalikan kategori hasil SVM, atau null bila model belum ada / teks ditolak / gagal.
     * Tidak pernah mengarang kategori.
     */
    public static function prediksi(string $teks): ?string
    {
        $dir = base_path('ml');

        if (!is_file($dir . '/model_svm.joblib')) {
            return null;
        }

        try {
            $proses = new Process(
                [env('SVM_PYTHON', 'python'), $dir . '/predict.py'],
                $dir,
                null,
                $teks,
                15
            );
            $proses->run();

            if (!$proses->isSuccessful()) {
                Log::warning('Klasifikasi SVM gagal: ' . $proses->getErrorOutput());
                return null;
            }

            $hasil = json_decode($proses->getOutput(), true);
            return $hasil['kategori'] ?? null;
        } catch (\Throwable $e) {
            Log::warning('Klasifikasi SVM error: ' . $e->getMessage());
            return null;
        }
    }
}