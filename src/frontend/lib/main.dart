
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/jasty_cubit.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell_screen.dart';
import 'services/jasty_api_service.dart';
import 'theme/jasty_theme.dart';

void main() {
  runApp(const JastyApp());
}

class JastyApp extends StatelessWidget {
  const JastyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => JastyCubit(JastyApiService())..initApp(),
      child: MaterialApp(
        title: 'JASTY - Jambi Smart Healthy',
        debugShowCheckedModeBanner: false,
        theme: buildJastyTheme(),
        home: BlocBuilder<JastyCubit, JastyState>(
          builder: (context, state) {
            if (state.isLoading && state.user == null) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(
                    color: JastyColors.orangePrimary,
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
      ),
    );
  }
}
