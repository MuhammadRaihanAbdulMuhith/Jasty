import 'package:flutter/material.dart';
import 'jasty_theme.dart';


class AppTheme {
  static const Color seedColor = JastyColors.orangePrimary;
  /// Tema untuk Mode Terang (Bright Mode).
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
      primary: JastyColors.orangePrimary,
      surface: JastyColors.bgCream,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: JastyColors.bgCream,

      // Mengatur gaya AppBar secara global agar tidak perlu ditulis ulang di tiap halaman.
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: JastyColors.bgCream,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // Mengatur gaya tombol utama (ElevatedButton) secara global.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // Mengatur gaya Card secara global agar seragam di mode terang.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }

  /// Tema untuk Mode Gelap (Dark Mode).
  static ThemeData get darkTheme {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );

    final colorScheme = baseScheme.copyWith(
      primary: const Color(0xFFFB923C),
      onPrimary: const Color(0xFF1F1209),
      surface: const Color(0xFF121417),
      surfaceContainerLow: const Color(0xFF1B1F24),
      surfaceContainer: const Color(0xFF21262D),
      surfaceContainerHigh: const Color(0xFF272D35),
      surfaceContainerHighest: const Color(0xFF2F3640),
      outlineVariant: const Color(0xFF333B46),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,

      // AppBar pada mode gelap otomatis memakai latar gelap dan ikon/teks terang.
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      // ElevatedButton tetap seragam bentuk & padding-nya di mode gelap.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // Card pada mode gelap memakai warna permukaan gelap dengan garis tepi halus.
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
