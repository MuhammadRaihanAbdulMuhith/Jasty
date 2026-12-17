import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/konsultasi_online_model.dart';
import 'jasty_api_service.dart';

class KonsultasiApiService {
  final JastyApiService _auth = JastyApiService();

  Future<Map<String, String>> _headers() async {
    final token = await _auth.getToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _parse(http.Response response) {
    Map<String, dynamic> body;

    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception(
        'Respons server tidak valid (${response.statusCode}).',
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        body['status'] == true) {
      return body;
    }

    throw Exception(
      body['message']?.toString() ??
          'Terjadi kesalahan (${response.statusCode}).',
    );
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(),
    );

    return _parse(response);
  }

  Future<Map<String, dynamic>> _post(
    String path, [
    Map<String, dynamic>? data,
  ]) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}$path'),
      headers: await _headers(),
      body: jsonEncode(data ?? {}),
    );

    return _parse(response);
  }

  List<Map<String, dynamic>> _list(dynamic raw) {
    return (raw as List? ?? [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<List<PoliModel>> fetchPoli() async {
    final body = await _get('/poli');

    return _list(body['data'])
        .map((item) => PoliModel.fromJson(item))
        .toList();
  }

  Future<List<DokterModel>> fetchDokter({
    int? idPoli,
    String? q,
  }) async {
    final params = <String, String>{
      if (idPoli != null) 'id_poli': '$idPoli',
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
    };

    final path = params.isEmpty
        ? '/dokter'
        : '/dokter?${Uri(queryParameters: params).query}';

    final body = await _get(path);

    return _list(body['data'])
        .map((item) => DokterModel.fromJson(item))
        .toList();
  }

  Future<List<KonsultasiItem>> fetchKonsultasi() async {
    final body = await _get('/konsultasi');

    return _list(body['data'])
        .map((item) => KonsultasiItem.fromJson(item))
        .toList();
  }

  Future<KonsultasiItem> buatKonsultasi({
    required int idDokter,
    required String keluhan,
  }) async {
    final body = await _post('/konsultasi', {
      'id_dokter': idDokter,
      'keluhan': keluhan,
    });

    return KonsultasiItem.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<({
    List<PesanModel> pesan,
    String status,
    String? tanggapan,
  })> ambilPesan(int idKonsultasi, int afterId) async {
    final body = await _get(
      '/konsultasi/$idKonsultasi/pesan?after_id=$afterId',
    );

    final info = Map<String, dynamic>.from(
      body['konsultasi'] as Map? ?? {},
    );

    return (
      pesan: _list(body['data'])
          .map((item) => PesanModel.fromJson(item))
          .toList(),
      status: info['status']?.toString() ?? 'Menunggu',
      tanggapan: info['tanggapan_dokter']?.toString(),
    );
  }

  Future<PesanModel> kirimPesan(
    int idKonsultasi,
    String isi,
  ) async {
    final body = await _post(
      '/konsultasi/$idKonsultasi/pesan',
      {'isi': isi},
    );

    return PesanModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<({
    List<NotifikasiModel> data,
    int belumDibaca,
  })> fetchNotifikasi() async {
    final body = await _get('/notifikasi');

    return (
      data: _list(body['data'])
          .map((item) => NotifikasiModel.fromJson(item))
          .toList(),
      belumDibaca:
          int.tryParse('${body['belum_dibaca'] ?? 0}') ?? 0,
    );
  }

  Future<void> bacaNotifikasi(int id) async {
    await _post('/notifikasi/$id/baca');
  }

  Future<void> bacaSemuaNotifikasi() async {
    await _post('/notifikasi/baca-semua');
  }
}