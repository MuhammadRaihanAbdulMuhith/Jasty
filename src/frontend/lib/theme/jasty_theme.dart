import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Palet warna identitas brand JASTY.
///
/// Catatan (Modul 6):
/// Untuk warna yang harus berubah antara Bright Mode dan Dark Mode
/// (misalnya latar halaman, latar kartu, warna teks utama/sekunder, dan border),
/// gunakan `Theme.of(context).colorScheme` dan `Theme.of(context).scaffoldBackgroundColor`
/// daripada menuliskan konstanta warna statis secara langsung.
class JastyColors {
  static const Color bgCream = Color(0xFFFFFDF9);
  static const Color cardWarm = Color(0xFFFFF7ED);
  static const Color orangePrimary = Color(0xFFF97316);
  static const Color orangeDark = Color(0xFFEA580C);
  static const Color orangeSoft = Color(0xFFFFEDD5);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderSoft = Color(0xFFFED7AA);
  static const Color greenSuccess = Color(0xFF16A34A);
  static const Color greenBg = Color(0xFFDCFCE7);
}

/// Fungsi pembantu untuk mengambil tema terang default dari [AppTheme].
ThemeData buildJastyTheme() => AppTheme.lightTheme;
