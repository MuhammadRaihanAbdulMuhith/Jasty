import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/antrean_model.dart';
import '../models/chat_message_model.dart';
import '../models/knowledge_model.dart';
import '../models/konsultasi_model.dart';
import '../models/user_model.dart';
import '../services/jasty_api_service.dart';

class JastyState {
  final bool isLoading;
  final bool isSendingChat;
  final String? errorMessage;
  final UserModel? user;
  final int navIndex;
  final List<KnowledgeModel> knowledgeList;
  final List<ChatMessageModel> messages;
  final AntreanModel? antreanAktif;
  final List<AntreanModel> riwayatAntrean;
  final List<KonsultasiModel> konsultasiList;

  const JastyState({
    this.isLoading = false,
    this.isSendingChat = false,
    this.errorMessage,
    this.user,
    this.navIndex = 0,
    this.knowledgeList = const [],
    this.messages = const [],
    this.antreanAktif,
    this.riwayatAntrean = const [],
    this.konsultasiList = const [],
  });

  JastyState copyWith({
    bool? isLoading,
    bool? isSendingChat,
    String? errorMessage,
    bool clearError = false,
    UserModel? user,
    bool clearUser = false,
    int? navIndex,
    List<KnowledgeModel>? knowledgeList,
    List<ChatMessageModel>? messages,
    AntreanModel? antreanAktif,
    bool clearAntreanAktif = false,
    List<AntreanModel>? riwayatAntrean,
    List<KonsultasiModel>? konsultasiList,
  }) {
    return JastyState(
      isLoading: isLoading ?? this.isLoading,
      isSendingChat: isSendingChat ?? this.isSendingChat,
      errorMessage: clearError
          ? null
          : (errorMessage ?? this.errorMessage),
      user: clearUser ? null : (user ?? this.user),
      navIndex: navIndex ?? this.navIndex,
      knowledgeList: knowledgeList ?? this.knowledgeList,
      messages: messages ?? this.messages,
      antreanAktif: clearAntreanAktif
          ? null
          : (antreanAktif ?? this.antreanAktif),
      riwayatAntrean: riwayatAntrean ?? this.riwayatAntrean,
      konsultasiList: konsultasiList ?? this.konsultasiList,
    );
  }
}

class JastyCubit extends Cubit<JastyState> {
  final JastyApiService _api;

  JastyCubit(this._api) : super(const JastyState());

  Future<void> initApp() async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      final token = await _api.getToken();
      final savedUser = await _api.getSavedUser();

      if (token != null && savedUser != null) {
        // Jika akun pasien sudah login sebelumnya, muat dulu antrean dari
        // penyimpanan lokal agar nomor antrean tetap tampil saat web dibuka ulang.
        if (savedUser.role == 'pasien') {
          final localAntrean = await _api.getLocalAntrean(savedUser);
          final localCard = localAntrean.aktif ??
              (localAntrean.riwayat.isNotEmpty ? localAntrean.riwayat.first : null);
          emit(state.copyWith(
            user: savedUser,
            antreanAktif: localCard,
            clearAntreanAktif: localCard == null,
            riwayatAntrean: localAntrean.riwayat,
          ));
        } else {
          emit(state.copyWith(user: savedUser));
        }

        List<KnowledgeModel>? kb;
        try {
          kb = await _api.fetchKnowledge();
        } catch (_) {}

        await refreshDashboardData(
          user: savedUser,
          kb: kb,
        );
      } else {
        final kb = await _api.fetchKnowledge();
        emit(state.copyWith(
          isLoading: false,
          knowledgeList: kb,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> refreshDashboardData({
    UserModel? user,
    List<KnowledgeModel>? kb,
  }) async {
    try {
      final activeUser = user ?? state.user;
      List<KnowledgeModel> knowledge = kb ?? state.knowledgeList;
      if (kb == null) {
        try {
          knowledge = await _api.fetchKnowledge();
        } catch (_) {}
      }

      // Endpoint antrean dan konsultasi yang tersedia
      // saat ini merupakan endpoint khusus pasien.
      // Dokter dan petugas tidak boleh menggunakan
      // endpoint tersebut sebagai pengganti API role mereka.

      final isPatient = activeUser?.role == 'pasien';

      List<AntreanModel> riwayatList = isPatient ? state.riwayatAntrean : const <AntreanModel>[];
      AntreanModel? antreanUntukCard = isPatient ? state.antreanAktif : null;

      if (isPatient && activeUser != null) {
        try {
          final antreanRes = await _api.fetchAntrean();
          riwayatList = antreanRes.riwayat;
          antreanUntukCard = antreanRes.aktif;

          if (antreanUntukCard == null && riwayatList.isNotEmpty) {
            antreanUntukCard = riwayatList.first;
          }

          // Simpan data terbaru dari server ke penyimpanan lokal akun ini.
          await _api.saveLocalAntrean(
            user: activeUser,
            aktif: antreanRes.aktif,
            riwayat: riwayatList,
          );
        } catch (_) {
          // Jika server gagal diakses (misalnya offline), pertahankan data antrean lokal.
        }
      }

      List<KonsultasiModel> konsulRes = isPatient ? state.konsultasiList : const <KonsultasiModel>[];
      if (isPatient) {
        try {
          konsulRes = await _api.fetchKonsultasi();
        } catch (_) {}
      }

      final initialMessages = state.messages.isEmpty
          ? [
              ChatMessageModel(
                text:
                    'Halo! Saya Asisten Informasi JASTY. Silakan tanyakan jadwal poli, syarat BPJS, atau alur rujukan Puskesmas Putri Ayu.',
                isUser: false,
                statusRespon: 'SUCCESS',
                waktu: formatCurrentTime(),
              ),
            ]
          : state.messages;

      emit(state.copyWith(
        isLoading: false,
        user: activeUser,
        knowledgeList: knowledge,
        antreanAktif: antreanUntukCard,
        clearAntreanAktif: antreanUntukCard == null,
        riwayatAntrean: riwayatList,
        konsultasiList: konsulRes,
        messages: initialMessages,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> login(
    String email,
    String password,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      final res = await _api.login(email, password);

      final user = UserModel.fromJson(
        (res['user'] as Map).cast<String, dynamic>(),
      );

      // Muat dulu cache antrean lokal akun ini sebelum sinkronisasi server.
      if (user.role == 'pasien') {
        final localAntrean = await _api.getLocalAntrean(user);
        final localCard = localAntrean.aktif ??
            (localAntrean.riwayat.isNotEmpty ? localAntrean.riwayat.first : null);
        emit(state.copyWith(
          user: user,
          antreanAktif: localCard,
          clearAntreanAktif: localCard == null,
          riwayatAntrean: localAntrean.riwayat,
        ));
      }

      await refreshDashboardData(user: user);

      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      ));

      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? nik,
    String? noTelepon,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      await _api.register(
        name: name,
        email: email,
        password: password,
        nik: nik,
        noTelepon: noTelepon,
      );

      emit(state.copyWith(
        isLoading: false,
      ));

      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      ));

      return false;
    }
  }

  Future<void> updateLoggedInUser({
    required String name,
    required String nik,
    required String noTelepon,
  }) async {
    final current = state.user;

    if (current == null) return;

    final updatedMap = <String, dynamic>{
      'id': current.id,
      'name': name,
      'email': current.email,
      'nik': nik,
      'no_telepon': noTelepon,
      'role': current.role,
    };

    final token = await _api.getToken();

    if (token != null) {
      await _api.saveSession(
        token,
        updatedMap,
      );
    }

    emit(state.copyWith(
      user: UserModel.fromJson(updatedMap),
    ));
  }

  Future<void> logout() async {
    emit(state.copyWith(isLoading: true));

    try {
      await _api.logout();
    } finally {
      emit(const JastyState());
    }
  }

  void changeNavIndex(int index) {
    emit(state.copyWith(
      navIndex: index,
    ));
  }

  Future<void> sendChatMessage(String text) async {
    final clean = text.trim();

    if (clean.isEmpty || state.isSendingChat) {
      return;
    }

    final userTime = formatCurrentTime();

    final updatedWithUser = [
      ...state.messages,
      ChatMessageModel(
        text: clean,
        isUser: true,
        waktu: userTime,
      ),
    ];

    emit(state.copyWith(
      messages: updatedWithUser,
      isSendingChat: true,
      clearError: true,
    ));

    try {
      final data = await _api.askChatbot(clean);

      final botMsg = ChatMessageModel(
        text: data['balasan']?.toString() ?? '',
        isUser: false,
        intent: data['intent']?.toString(),
        statusRespon: data['status_respon']?.toString(),
        waktu: formatCurrentTime(),
      );

      emit(state.copyWith(
        messages: [
          ...state.messages,
          botMsg,
        ],
        isSendingChat: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            text:
                'Maaf, terjadi gangguan koneksi ke server JASTY.',
            isUser: false,
            statusRespon: 'FALLBACK',
            waktu: formatCurrentTime(),
          ),
        ],
        isSendingChat: false,
      ));
    }
  }

  Future<bool> ambilAntrean({
    String? namaPasien,
    required String puskesmas,
    required String poli,
    required String penjamin,
    required String tanggalKunjungan,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      final created = await _api.createAntrean(
        namaPasien: namaPasien,
        puskesmas: puskesmas,
        poli: poli,
        penjamin: penjamin,
        tanggalKunjungan: tanggalKunjungan,
      );

      final updatedRiwayat = [
        created,
        ...state.riwayatAntrean.where((item) => item.idAntrean != created.idAntrean),
      ];

      final activeUser = state.user;
      if (activeUser != null) {
        await _api.saveLocalAntrean(
          user: activeUser,
          aktif: created,
          riwayat: updatedRiwayat,
        );
      }

      emit(state.copyWith(
        antreanAktif: created,
        riwayatAntrean: updatedRiwayat,
      ));

      await refreshDashboardData();

      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      ));

      return false;
    }
  }

  Future<void> batalkanAntrean(int idAntrean) async {
    emit(state.copyWith(
      isLoading: true,
    ));

    await _api.cancelAntrean(idAntrean);

    final updatedRiwayat = state.riwayatAntrean
        .map(
          (item) => item.idAntrean == idAntrean
              ? item.copyWith(statusKehadiran: 'Tidak hadir')
              : item,
        )
        .toList();

    final activeUser = state.user;
    if (activeUser != null) {
      await _api.saveLocalAntrean(
        user: activeUser,
        aktif: null,
        riwayat: updatedRiwayat,
      );
    }

    await refreshDashboardData();
  }

  Future<bool> kirimKonsultasi({
    required String poli,
    required String namaDokter,
    required String keluhan,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
    ));

    try {
      await _api.createKonsultasi(
        poli: poli,
        namaDokter: namaDokter,
        keluhan: keluhan,
      );

      await refreshDashboardData();

      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceFirst(
          'Exception: ',
          '',
        ),
      ));

      return false;
    }
  }
}

String formatCurrentTime() {
  final now = DateTime.now();

  final h = now.hour.toString().padLeft(2, '0');
  final m = now.minute.toString().padLeft(2, '0');

  return '$h.$m';
}