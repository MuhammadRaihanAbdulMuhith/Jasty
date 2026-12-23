import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/jasty_cubit.dart';
import 'cubits/theme_cubit.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell_screen.dart';
import 'services/jasty_api_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const JastyApp());
}

/// Root widget aplikasi JASTY.
///
/// Alur penerapan tema (sesuai Modul 6):
/// 1. [MultiBlocProvider] mendaftarkan dua pengelola state di akar aplikasi:
///    - [JastyCubit] untuk data autentikasi, antrean, chatbot, dan konsultasi.
///    - [ThemeCubit] untuk menyimpan dan mengganti [ThemeMode] (terang/gelap).
/// 2. [BlocBuilder<ThemeCubit, ThemeMode>] mendengarkan perubahan state dari [ThemeCubit].
/// 3. Setiap kali `ThemeCubit.toggle()` dipanggil dari [ThemeToggleButton],
///    `BlocBuilder` membangun ulang [MaterialApp] dengan `themeMode` terbaru:
///    - Jika `ThemeMode.light` -> [MaterialApp] memakai [AppTheme.lightTheme].
///    - Jika `ThemeMode.dark`  -> [MaterialApp] memakai [AppTheme.darkTheme].
///    - Jika `ThemeMode.system` -> mengikuti pengaturan terang/gelap perangkat.
class JastyApp extends StatelessWidget {
  const JastyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => JastyCubit(JastyApiService())..initApp(),
        ),
        BlocProvider(
          create: (_) => ThemeCubit()..loadTheme(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'JASTY - Jambi Smart Healthy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: BlocBuilder<JastyCubit, JastyState>(
              builder: (context, state) {
                if (state.isLoading && state.user == null) {
                  return Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  );
                }
                if (state.user != null) {
                  return const MainShellScreen();
                }
                return const AuthScreen();
              },
            ),
          );
        },
      ),
    );
  }
}
