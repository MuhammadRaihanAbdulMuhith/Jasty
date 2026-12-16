class AntreanModel {
  final int idAntrean;
  final String? namaPasien;
  final String nomorAntrean;
  final String puskesmas;
  final String poli;
  final String penjamin;
  final String tanggalKunjungan;
  final String jamEstimasi;
  final String statusKehadiran;

  AntreanModel({
    required this.idAntrean,
    this.namaPasien,
    required this.nomorAntrean,
    required this.puskesmas,
    required this.poli,
    required this.penjamin,
    required this.tanggalKunjungan,
    required this.jamEstimasi,
    required this.statusKehadiran,
  });

  factory AntreanModel.fromJson(Map<String, dynamic> json) => AntreanModel(
        idAntrean: json['id_antrean'] ?? 0,
        namaPasien: json['nama_pasien']?.toString(),
        nomorAntrean: json['nomor_antrean'] ?? '-',
        puskesmas: json['puskesmas'] ?? 'Puskesmas Putri Ayu',
        poli: json['poli'] ?? 'Umum',
        penjamin: json['penjamin'] ?? 'BPJS Kesehatan',
        tanggalKunjungan: json['tanggal_kunjungan'] ?? '',
        jamEstimasi: json['jam_estimasi'] ?? '09.45',
        statusKehadiran: json['status_kehadiran'] ?? 'Belum hadir',
      );
}