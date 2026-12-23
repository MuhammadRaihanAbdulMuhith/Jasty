import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/antrean_model.dart';
import '../models/knowledge_model.dart';
import '../models/konsultasi_model.dart';
import '../models/pesan_model.dart';
import '../models/user_model.dart';

class JastyApiService {
  static const String _tokenKey = 'jasty_auth_token';
  static const String _userKey = 'jasty_auth_user';
  static const String _antreanAktifPrefix = 'jasty_antrean_aktif_';
  static const String _riwayatAntreanPrefix = 'jasty_riwayat_antrean_';

  String _antreanAccountKey(UserModel user) {
    final email = user.email.trim().toLowerCase();
    return user.id > 0 ? 'id_${user.id}' : 'email_$email';
  }

  /// Menyimpan data antrean aktif & riwayat ke penyimpanan lokal per akun.
  /// Di Flutter Web, SharedPreferences otomatis tersimpan di localStorage browser.
  Future<void> saveLocalAntrean({
    required UserModel user,
    required AntreanModel? aktif,
    required List<AntreanModel> riwayat,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final accountKey = _antreanAccountKey(user);

    if (aktif != null) {
      await prefs.setString(
        '$_antreanAktifPrefix$accountKey',
        jsonEncode(aktif.toJson()),
      );
    } else {
      await prefs.remove('$_antreanAktifPrefix$accountKey');
    }

    await prefs.setString(
      '$_riwayatAntreanPrefix$accountKey',
      jsonEncode(riwayat.map((item) => item.toJson()).toList()),
    );
  }

  /// Membaca antrean aktif & riwayat yang tersimpan di penyimpanan lokal untuk akun [user].
  Future<({AntreanModel? aktif, List<AntreanModel> riwayat})> getLocalAntrean(
    UserModel user,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final accountKey = _antreanAccountKey(user);

    AntreanModel? aktif;
    final rawAktif = prefs.getString('$_antreanAktifPrefix$accountKey');
    if (rawAktif != null && rawAktif.isNotEmpty) {
      final decoded = jsonDecode(rawAktif);
      if (decoded is Map) {
        aktif = AntreanModel.fromJson(decoded.cast<String, dynamic>());
      }
    }

    final riwayat = <AntreanModel>[];
    final rawRiwayat = prefs.getString('$_riwayatAntreanPrefix$accountKey');
    if (rawRiwayat != null && rawRiwayat.isNotEmpty) {
      final decoded = jsonDecode(rawRiwayat);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) {
            riwayat.add(AntreanModel.fromJson(item.cast<String, dynamic>()));
          }
        }
      }
    }

    return (aktif: aktif, riwayat: riwayat);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<UserModel?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return UserModel.fromJson(decoded as Map<String, dynamic>);
  }

  Future<void> saveSession(String token, Map userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(userJson));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Map<String, String> _headers({String? token}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body) as Map;
    if (res.statusCode == 200 && body['status'] == true) {
      final userMap = body['user'] as Map;
      await saveSession(body['token'].toString(), userMap);
      return body;
    }
    throw Exception(body['message']?.toString() ?? 'Login gagal.');
  }

  Future register({
    required String name,
    required String email,
    required String password,
    String? nik,
    String? noTelepon,
  }) async {
    final payload = <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
    };
    if (nik != null && nik.isNotEmpty) {
      payload['nik'] = nik;
    }
    if (noTelepon != null && noTelepon.isNotEmpty) {
      payload['no_telepon'] = noTelepon;
    }

    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/register'),
      headers: _headers(),
      body: jsonEncode(payload),
    );
    final body = jsonDecode(res.body) as Map;
    if ((res.statusCode == 200 || res.statusCode == 201) && body['status'] == true) {
      return body;
    }
    throw Exception(body['message']?.toString() ?? 'Registrasi gagal.');
  }

  Future<void> logout() async {
    final token = await getToken();
    if (token != null) {
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/logout'),
        headers: _headers(token: token),
      );
    }
    await clearSession();
  }

  Future<List<KnowledgeModel>> fetchKnowledge() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/knowledge'),
      headers: _headers(),
    );
    final body = jsonDecode(res.body) as Map;
    final rawList = body['data'];
    if (rawList is! List) return [];
    return rawList
        .map((item) => KnowledgeModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future askChatbot(String pesan) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/chat/ask'),
      headers: _headers(token: token),
      body: jsonEncode({'pesan': pesan}),
    );
    final body = jsonDecode(res.body) as Map;
    if (res.statusCode == 200 && body['status'] == true) {
      return (body['data'] as Map?) ?? {};
    }
    throw Exception(body['message']?.toString() ?? 'Gagal mengirim pesan chatbot.');
  }

  Future<({AntreanModel? aktif, List<AntreanModel> riwayat})> fetchAntrean() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/antrean'),
      headers: _headers(token: token),
    );
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat antrean.');
    }
    final body = jsonDecode(res.body) as Map;
    if (body['status'] == false) {
      throw Exception(body['message']?.toString() ?? 'Gagal memuat antrean.');
    }
    final aktifMap = body['antrean_aktif'];
    final aktif = aktifMap is Map
        ? AntreanModel.fromJson(aktifMap.cast<String, dynamic>())
        : null;
    final rawRiwayat = body['riwayat'];
    final riwayat = rawRiwayat is List
        ? rawRiwayat
            .map((item) => AntreanModel.fromJson((item as Map).cast<String, dynamic>()))
            .toList()
        : <AntreanModel>[];
    return (aktif: aktif, riwayat: riwayat);
  }

  Future<AntreanModel> createAntrean({
    String? namaPasien,
    required String puskesmas,
    required String poli,
    required String penjamin,
    required String tanggalKunjungan,
  }) async {
    final token = await getToken();
    final payload = <String, dynamic>{
      'puskesmas': puskesmas,
      'poli': poli,
      'penjamin': penjamin,
      'tanggal_kunjungan': tanggalKunjungan,
    };
    final cleanName = namaPasien?.trim();
    if (cleanName != null && cleanName.isNotEmpty) {
      payload['nama_pasien'] = cleanName;
    }
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/antrean'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    final body = jsonDecode(res.body) as Map;
    if ((res.statusCode == 200 || res.statusCode == 201) && body['status'] == true) {
      final dataMap = (body['data'] as Map).cast<String, dynamic>();
      return AntreanModel.fromJson(dataMap);
    }
    throw Exception(body['message']?.toString() ?? 'Gagal mengambil antrean.');
  }

  Future<void> cancelAntrean(int idAntrean) async {
    final token = await getToken();
    await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/antrean/$idAntrean/cancel'),
      headers: _headers(token: token),
    );
  }

  Future<List<KonsultasiModel>> fetchKonsultasi() async {
    final token = await getToken();
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/konsultasi'),
      headers: _headers(token: token),
    );
    final body = jsonDecode(res.body) as Map;
    final rawList = body['data'];
    if (rawList is! List) return [];
    return rawList
        .map((item) => KonsultasiModel.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

    Future<KonsultasiModel> createKonsultasi({
    required String poli,
    required String namaDokter,
    required String keluhan,
  }) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/konsultasi'),
      headers: _headers(token: token),
      body: jsonEncode({
        'poli': poli,
        'nama_dokter': namaDokter,
        'keluhan': keluhan,
      }),
    );
    final body = jsonDecode(res.body) as Map;
    if ((res.statusCode == 200 || res.statusCode == 201) && body['status'] == true) {
      final dataMap = (body['data'] as Map).cast<String, dynamic>();
      return KonsultasiModel.fromJson(dataMap);
    }
    throw Exception(body['message']?.toString() ?? 'Gagal mengirim konsultasi.');
  }
}
