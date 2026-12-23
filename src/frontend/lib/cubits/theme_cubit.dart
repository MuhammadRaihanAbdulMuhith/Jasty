import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [ThemeCubit] bertugas mengelola state mode tampilan aplikasi (Bright/Dark Mode)
/// menggunakan tipe state bawaan Flutter yaitu [ThemeMode], sekaligus menyimpannya
/// ke penyimpanan lokal (`SharedPreferences`) agar pilihan tema tetap diingat
/// saat aplikasi atau web ditutup lalu dibuka lagi.
class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeModeKey = 'jasty_theme_mode';

  ThemeCubit() : super(ThemeMode.system);

  /// Membaca pilihan tema terakhir yang tersimpan di penyimpanan lokal.
  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeModeKey);
      if (saved == 'dark') {
        emit(ThemeMode.dark);
      } else if (saved == 'light') {
        emit(ThemeMode.light);
      } else if (saved == 'system') {
        emit(ThemeMode.system);
      }
    } catch (_) {
      // Abaikan jika penyimpanan lokal belum tersedia pada lingkungan tertentu.
    }
  }

  Future<void> _saveTheme(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
      };
      await prefs.setString(_themeModeKey, value);
    } catch (_) {}
  }

  /// Mengganti mode antara gelap (Dark Mode) dan terang (Bright Mode)
  /// lalu menyimpannya ke penyimpanan lokal.
  void toggle([Brightness? currentBrightness]) {
    final isCurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system && currentBrightness == Brightness.dark);
    final nextMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;

    emit(nextMode);
    _saveTheme(nextMode);
  }

  /// Mengatur [ThemeMode] secara eksplisit dan menyimpannya ke penyimpanan lokal.
  void setThemeMode(ThemeMode mode) {
    emit(mode);
    _saveTheme(mode);
  }
}
