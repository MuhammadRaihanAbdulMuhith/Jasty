import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jasty/cubits/jasty_cubit.dart';
import 'package:jasty/cubits/theme_cubit.dart';
import 'package:jasty/models/antrean_model.dart';
import 'package:jasty/models/knowledge_model.dart';
import 'package:jasty/models/konsultasi_model.dart';
import 'package:jasty/models/user_model.dart';
import 'package:jasty/screens/home_tab.dart';
import 'package:jasty/services/jasty_api_service.dart';
import 'package:jasty/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OfflineApiService extends JastyApiService {
  @override
  Future<List<KnowledgeModel>> fetchKnowledge() async {
    throw Exception('Offline');
  }

  @override
  Future<({AntreanModel? aktif, List<AntreanModel> riwayat})> fetchAntrean() async {
    throw Exception('Offline');
  }

  @override
  Future<List<KonsultasiModel>> fetchKonsultasi() async {
    throw Exception('Offline');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AntreanModel toJson & fromJson keeps B-001 fields intact', () {
    final original = AntreanModel(
      idAntrean: 7,
      namaPasien: 'Sari',
      nomorAntrean: 'B-001',
      puskesmas: 'Puskesmas Putri Ayu',
      poli: 'Gigi',
      penjamin: 'BPJS Kesehatan',
      tanggalKunjungan: '2026-12-24',
      jamEstimasi: '10.00',
      statusKehadiran: 'Belum hadir',
    );

    final restored = AntreanModel.fromJson(original.toJson());
    expect(restored.idAntrean, 7);
    expect(restored.namaPasien, 'Sari');
    expect(restored.nomorAntrean, 'B-001');
    expect(restored.poli, 'Gigi');
    expect(restored.statusKehadiran, 'Belum hadir');
  });

  test('saveLocalAntrean and getLocalAntrean isolate data per user account', () async {
    final api = JastyApiService();
    final userA = UserModel(id: 1, name: 'Akun A', email: 'a@example.com', role: 'pasien');
    final userB = UserModel(id: 2, name: 'Akun B', email: 'b@example.com', role: 'pasien');

    final antreanA = AntreanModel(
      idAntrean: 11,
      namaPasien: 'Akun A',
      nomorAntrean: 'B-001',
      puskesmas: 'Puskesmas Putri Ayu',
      poli: 'Gigi',
      penjamin: 'BPJS Kesehatan',
      tanggalKunjungan: '2026-12-24',
      jamEstimasi: '10.00',
      statusKehadiran: 'Belum hadir',
    );

    await api.saveLocalAntrean(user: userA, aktif: antreanA, riwayat: [antreanA]);

    final loadedA = await api.getLocalAntrean(userA);
    final loadedB = await api.getLocalAntrean(userB);

    expect(loadedA.aktif?.nomorAntrean, 'B-001');
    expect(loadedA.riwayat.length, 1);
    expect(loadedB.aktif, isNull);
    expect(loadedB.riwayat, isEmpty);
  });

  testWidgets('JastyCubit restores B-001 from SharedPreferences on reopen and shows it on HomeTab', (
    WidgetTester tester,
  ) async {
    final api = _OfflineApiService();
    final userMap = {
      'id': 5,
      'name': 'Budi',
      'email': 'budi@example.com',
      'role': 'pasien',
    };
    final user = UserModel.fromJson(userMap);
    final antrean = AntreanModel(
      idAntrean: 99,
      namaPasien: 'Budi',
      nomorAntrean: 'B-001',
      puskesmas: 'Puskesmas Putri Ayu',
      poli: 'Gigi',
      penjamin: 'BPJS Kesehatan',
      tanggalKunjungan: '2026-12-24',
      jamEstimasi: '10.00',
      statusKehadiran: 'Belum hadir',
    );

    await api.saveSession('token-123', userMap);
    await api.saveLocalAntrean(user: user, aktif: antrean, riwayat: [antrean]);

    // Simulasikan web ditutup dan dibuka kembali dengan JastyCubit baru
    final cubit = JastyCubit(api);
    final themeCubit = ThemeCubit();
    addTearDown(() async {
      await cubit.close();
      await themeCubit.close();
    });

    await cubit.initApp();

    expect(cubit.state.user?.email, 'budi@example.com');
    expect(cubit.state.antreanAktif?.nomorAntrean, 'B-001');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: themeCubit),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: HomeTab()),
        ),
      ),
    );

    expect(find.text('No. B-001'), findsOneWidget);
    expect(find.text('Puskesmas Putri Ayu • Poli Gigi'), findsOneWidget);
  });

  test('ThemeCubit persists ThemeMode in SharedPreferences across restarts', () async {
    final first = ThemeCubit();
    first.toggle(Brightness.light);
    expect(first.state, ThemeMode.dark);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await first.close();

    final second = ThemeCubit();
    await second.loadTheme();
    expect(second.state, ThemeMode.dark);
    await second.close();
  });
}
