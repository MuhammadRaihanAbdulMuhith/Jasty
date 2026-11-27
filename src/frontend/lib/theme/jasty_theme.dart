import 'package:flutter/material.dart';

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

ThemeData buildJastyTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: JastyColors.bgCream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: JastyColors.orangePrimary,
      primary: JastyColors.orangePrimary,
      surface: JastyColors.bgCream,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: JastyColors.bgCream,
      foregroundColor: JastyColors.textDark,
      elevation: 0,
    ),
  );
}