class PoliModel {
  final int id;
  final String nama;
  final String? deskripsi;

  PoliModel({
    required this.id,
    required this.nama,
    this.deskripsi,
  });

  factory PoliModel.fromJson(Map<String, dynamic> json) {
    return PoliModel(
      id: int.tryParse('${json['id_poli'] ?? json['id'] ?? 0}') ?? 0,
      nama: json['nama_poli']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
    );
  }
}

class JadwalModel {
  final String hari;
  final String jamMulai;
  final String jamSelesai;

  JadwalModel({
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
  });

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      hari: json['hari']?.toString() ?? '',
      jamMulai: json['jam_mulai']?.toString() ?? '',
      jamSelesai: json['jam_selesai']?.toString() ?? '',
    );
  }

  String get label => '$hari $jamMulai–$jamSelesai';
}

class DokterModel {
  final int id;
  final String nama;
  final String? spesialisasi;
  final int idPoli;
  final String namaPoli;
  final List<JadwalModel> jadwal;

  DokterModel({
    required this.id,
    required this.nama,
    this.spesialisasi,
    required this.idPoli,
    required this.namaPoli,
    required this.jadwal,
  });

  factory DokterModel.fromJson(Map<String, dynamic> json) {
    final rawJadwal = json['jadwal'] as List? ?? [];

    return DokterModel(
      id: int.tryParse(
            '${json['id_dokter'] ?? json['id'] ?? 0}',
          ) ??
          0,
      nama: json['nama_dokter']?.toString() ?? '',
      spesialisasi: json['spesialisasi']?.toString(),
      idPoli: int.tryParse('${json['id_poli'] ?? 0}') ?? 0,
      namaPoli: json['nama_poli']?.toString() ?? '',
      jadwal: rawJadwal
          .map(
            (item) => JadwalModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class KonsultasiItem {
  final int idKonsultasi;
  final int? idDokter;
  final String poli;
  final String namaDokter;
  final String keluhan;
  final String? tanggapanDokter;
  final String status;
  final String? kategoriKeluhan;
  final int belumDibaca;
  final String dibuat;

  KonsultasiItem({
    required this.idKonsultasi,
    this.idDokter,
    required this.poli,
    required this.namaDokter,
    required this.keluhan,
    this.tanggapanDokter,
    required this.status,
    this.kategoriKeluhan,
    this.belumDibaca = 0,
    this.dibuat = '',
  });

  factory KonsultasiItem.fromJson(Map<String, dynamic> json) {
    return KonsultasiItem(
      idKonsultasi: int.tryParse(
            '${json['id_konsultasi'] ?? json['id'] ?? 0}',
          ) ??
          0,
      idDokter: int.tryParse('${json['id_dokter'] ?? ''}'),
      poli: json['poli']?.toString() ??
          json['nama_poli']?.toString() ??
          '',
      namaDokter: json['nama_dokter']?.toString() ?? '',
      keluhan: json['keluhan']?.toString() ?? '',
      tanggapanDokter: json['tanggapan_dokter']?.toString(),
      status: json['status']?.toString() ?? 'Menunggu',
      kategoriKeluhan: json['kategori_keluhan']?.toString(),
      belumDibaca:
          int.tryParse('${json['belum_dibaca'] ?? 0}') ?? 0,
      dibuat: json['dibuat']?.toString() ??
          json['tanggal']?.toString() ??
          '',
    );
  }
}

class PesanModel {
  final int idPesan;
  final String peran;
  final String nama;
  final String isi;
  final String waktu;

  PesanModel({
    required this.idPesan,
    required this.peran,
    required this.nama,
    required this.isi,
    required this.waktu,
  });

  bool get dariPasien => peran == 'pasien';

  factory PesanModel.fromJson(Map<String, dynamic> json) {
    return PesanModel(
      idPesan: int.tryParse(
            '${json['id_pesan'] ?? json['id'] ?? 0}',
          ) ??
          0,
      peran: json['peran']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      isi: json['isi']?.toString() ?? '',
      waktu: json['waktu']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }
}

class NotifikasiModel {
  final int id;
  final int? idKonsultasi;
  final String judul;
  final String isi;
  final bool dibaca;
  final String waktu;

  NotifikasiModel({
    required this.id,
    this.idKonsultasi,
    required this.judul,
    required this.isi,
    required this.dibaca,
    required this.waktu,
  });

  factory NotifikasiModel.fromJson(Map<String, dynamic> json) {
    return NotifikasiModel(
      id: int.tryParse(
            '${json['id_notifikasi'] ?? json['id'] ?? 0}',
          ) ??
          0,
      idKonsultasi:
          int.tryParse('${json['id_konsultasi'] ?? ''}'),
      judul: json['judul']?.toString() ?? '',
      isi: json['isi']?.toString() ?? '',
      dibaca: json['dibaca'] == true ||
          json['dibaca'] == 1 ||
          json['dibaca'] == '1',
      waktu: json['waktu']?.toString() ??
          json['created_at']?.toString() ??
          '',
    );
  }
}