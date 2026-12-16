import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/konsultasi_online_model.dart';
import '../services/konsultasi_api_service.dart';

class KonsultasiState {
  final bool isLoadingDokter;
  final bool isSubmitting;
  final String? error;

  final List<PoliModel> poliList;
  final List<DokterModel> dokterList;
  final int? idPoliTerpilih;

  final List<KonsultasiItem> konsultasiList;
  final List<NotifikasiModel> notifikasiList;
  final int belumDibacaNotif;

  const KonsultasiState({
    this.isLoadingDokter = false,
    this.isSubmitting = false,
    this.error,
    this.poliList = const [],
    this.dokterList = const [],
    this.idPoliTerpilih,
    this.konsultasiList = const [],
    this.notifikasiList = const [],
    this.belumDibacaNotif = 0,
  });

  KonsultasiState copyWith({
    bool? isLoadingDokter,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    List<PoliModel>? poliList,
    List<DokterModel>? dokterList,
    int? idPoliTerpilih,
    bool clearPoli = false,
    List<KonsultasiItem>? konsultasiList,
    List<NotifikasiModel>? notifikasiList,
    int? belumDibacaNotif,
  }) {
    return KonsultasiState(
      isLoadingDokter:
          isLoadingDokter ?? this.isLoadingDokter,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      poliList: poliList ?? this.poliList,
      dokterList: dokterList ?? this.dokterList,
      idPoliTerpilih:
          clearPoli ? null : (idPoliTerpilih ?? this.idPoliTerpilih),
      konsultasiList: konsultasiList ?? this.konsultasiList,
      notifikasiList: notifikasiList ?? this.notifikasiList,
      belumDibacaNotif:
          belumDibacaNotif ?? this.belumDibacaNotif,
    );
  }
}

class KonsultasiCubit extends Cubit<KonsultasiState> {
  final KonsultasiApiService _api;

  int? _idPoli;
  String _kata = '';

  KonsultasiCubit(this._api) : super(const KonsultasiState());

  String _msg(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> muatAwal() async {
    emit(state.copyWith(
      isLoadingDokter: true,
      clearError: true,
    ));

    try {
      final poli = await _api.fetchPoli();
      final dokter = await _api.fetchDokter(
        idPoli: _idPoli,
        q: _kata,
      );
      final konsultasi = await _api.fetchKonsultasi();
      final notifikasi = await _api.fetchNotifikasi();

      if (isClosed) return;

      emit(state.copyWith(
        isLoadingDokter: false,
        poliList: poli,
        dokterList: dokter,
        konsultasiList: konsultasi,
        notifikasiList: notifikasi.data,
        belumDibacaNotif: notifikasi.belumDibaca,
      ));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoadingDokter: false,
        error: _msg(error),
      ));
    }
  }

  Future<void> _muatDokter() async {
    emit(state.copyWith(
      isLoadingDokter: true,
      clearError: true,
    ));

    try {
      final dokter = await _api.fetchDokter(
        idPoli: _idPoli,
        q: _kata,
      );

      if (isClosed) return;

      emit(state.copyWith(
        isLoadingDokter: false,
        dokterList: dokter,
      ));
    } catch (error) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoadingDokter: false,
        error: _msg(error),
      ));
    }
  }

  Future<void> pilihPoli(int? idPoli) async {
    _idPoli = idPoli;

    emit(state.copyWith(
      idPoliTerpilih: idPoli,
      clearPoli: idPoli == null,
    ));

    await _muatDokter();
  }

  Future<void> cariKata(String kata) async {
    _kata = kata;
    await _muatDokter();
  }

  Future<void> muatKonsultasi() async {
    try {
      final data = await _api.fetchKonsultasi();

      if (isClosed) return;

      emit(state.copyWith(konsultasiList: data));
    } catch (_) {}
  }

  Future<void> muatNotifikasi() async {
    try {
      final data = await _api.fetchNotifikasi();

      if (isClosed) return;

      emit(state.copyWith(
        notifikasiList: data.data,
        belumDibacaNotif: data.belumDibaca,
      ));
    } catch (_) {}
  }

  Future<void> bacaNotifikasi(int id) async {
    try {
      await _api.bacaNotifikasi(id);
    } catch (_) {}

    await muatNotifikasi();
  }

  Future<void> bacaSemuaNotifikasi() async {
    try {
      await _api.bacaSemuaNotifikasi();
    } catch (_) {}

    await muatNotifikasi();
  }

  Future<KonsultasiItem?> buatKonsultasi({
    required int idDokter,
    required String keluhan,
  }) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
    ));

    try {
      final item = await _api.buatKonsultasi(
        idDokter: idDokter,
        keluhan: keluhan,
      );

      final list = await _api.fetchKonsultasi();

      if (isClosed) return item;

      emit(state.copyWith(
        isSubmitting: false,
        konsultasiList: list,
      ));

      return item;
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(
          isSubmitting: false,
          error: _msg(error),
        ));
      }

      return null;
    }
  }

  Future<({
    List<PesanModel> pesan,
    String status,
    String? tanggapan,
  })> ambilPesan(int id, int afterId) {
    return _api.ambilPesan(id, afterId);
  }

  Future<PesanModel> kirimPesan(int id, String isi) {
    return _api.kirimPesan(id, isi);
  }
}