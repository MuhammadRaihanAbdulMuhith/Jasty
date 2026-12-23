import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/theme_cubit.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Memantau perubahan state ThemeCubit agar ikon selalu sinkron.
    final mode = context.watch<ThemeCubit>().state;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Menentukan apakah tampilan saat ini sedang gelap:
    // - langsung true jika mode == ThemeMode.dark
    // - atau jika mode == ThemeMode.system dan brightness aktif sedang Brightness.dark
    final isDark = mode == ThemeMode.dark ||
        (mode == ThemeMode.system && theme.brightness == Brightness.dark);

    return IconButton(
      // Saat gelap tampilkan ikon matahari (untuk pindah ke Bright Mode),
      // saat terang tampilkan ikon bulan (untuk pindah ke Dark Mode).
      icon: Icon(
        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
      ),
      tooltip: isDark ? 'Ganti ke Bright Mode' : 'Ganti ke Dark Mode',
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      onPressed: () {
        context.read<ThemeCubit>().toggle(theme.brightness);
      },
    );
  }
}
