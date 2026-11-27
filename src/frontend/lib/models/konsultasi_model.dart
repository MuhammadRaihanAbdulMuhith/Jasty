class KonsultasiModel {
  final int idKonsultasi;
  final String poli;
  final String namaDokter;
  final String keluhan;
  final String? tanggapanDokter;
  final String status;

  KonsultasiModel({
    required this.idKonsultasi,
    required this.poli,
    required this.namaDokter,
    required this.keluhan,
    this.tanggapanDokter,
    required this.status,
  });

  factory KonsultasiModel.fromJson(Map<String, dynamic> json) => KonsultasiModel(
        idKonsultasi: json['id_konsultasi'] ?? 0,
        poli: json['poli'] ?? '',
        namaDokter: json['nama_dokter'] ?? '',
        keluhan: json['keluhan'] ?? '',
        tanggapanDokter: json['tanggapan_dokter'],
        status: json['status'] ?? 'Dijawab',
      );
}