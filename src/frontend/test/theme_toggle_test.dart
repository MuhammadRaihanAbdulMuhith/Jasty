import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jasty/cubits/jasty_cubit.dart';
import 'package:jasty/cubits/theme_cubit.dart';
import 'package:jasty/screens/home_tab.dart';
import 'package:jasty/services/jasty_api_service.dart';
import 'package:jasty/theme/app_theme.dart';
import 'package:jasty/widgets/theme_toggle_button.dart';

void main() {
  test('AppTheme provides Material 3 lightTheme and darkTheme', () {
    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
  });

  test('ThemeCubit toggles between light and dark mode', () {
    final cubit = ThemeCubit();
    expect(cubit.state, ThemeMode.system);

    cubit.toggle(Brightness.light);
    expect(cubit.state, ThemeMode.dark);

    cubit.toggle(Brightness.dark);
    expect(cubit.state, ThemeMode.light);

    cubit.close();
  });

  testWidgets('ThemeToggleButton sits next to Chatbot button and toggles theme', (
    WidgetTester tester,
  ) async {
    final jastyCubit = JastyCubit(JastyApiService());
    final themeCubit = ThemeCubit();
    addTearDown(() async {
      await jastyCubit.close();
      await themeCubit.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: jastyCubit),
          BlocProvider.value(value: themeCubit),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const Scaffold(body: HomeTab()),
            );
          },
        ),
      ),
    );

    final toggleFinder = find.byType(ThemeToggleButton);
    final chatbotFinder = find.byTooltip('Asisten Chatbot JASTY');

    expect(toggleFinder, findsOneWidget);
    expect(chatbotFinder, findsOneWidget);

    // Pastikan tombol tema berada tepat di sebelah kiri tombol Asisten Chatbot JASTY
    final toggleCenter = tester.getCenter(toggleFinder);
    final chatbotCenter = tester.getCenter(chatbotFinder);
    expect(toggleCenter.dx, lessThan(chatbotCenter.dx));
    expect((toggleCenter.dy - chatbotCenter.dy).abs(), lessThan(5));

    // Mode awal terang -> tekan tombol -> berubah ke Dark Mode
    expect(
      Theme.of(tester.element(find.byType(HomeTab))).brightness,
      Brightness.light,
    );

    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    expect(themeCubit.state, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(HomeTab))).brightness,
      Brightness.dark,
    );

    // Tekan lagi -> kembali ke Bright Mode (Light)
    await tester.tap(toggleFinder);
    await tester.pumpAndSettle();

    expect(themeCubit.state, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(HomeTab))).brightness,
      Brightness.light,
    );
  });
}
