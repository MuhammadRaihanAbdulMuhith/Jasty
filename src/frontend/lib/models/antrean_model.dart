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

  /// Mengubah objek AntreanModel menjadi Map JSON agar bisa disimpan
  /// ke penyimpanan lokal (`SharedPreferences` / `localStorage` di web).
  Map<String, dynamic> toJson() => {
        'id_antrean': idAntrean,
        'nama_pasien': namaPasien,
        'nomor_antrean': nomorAntrean,
        'puskesmas': puskesmas,
        'poli': poli,
        'penjamin': penjamin,
        'tanggal_kunjungan': tanggalKunjungan,
        'jam_estimasi': jamEstimasi,
        'status_kehadiran': statusKehadiran,
      };

  AntreanModel copyWith({
    int? idAntrean,
    String? namaPasien,
    String? nomorAntrean,
    String? puskesmas,
    String? poli,
    String? penjamin,
    String? tanggalKunjungan,
    String? jamEstimasi,
    String? statusKehadiran,
  }) {
    return AntreanModel(
      idAntrean: idAntrean ?? this.idAntrean,
      namaPasien: namaPasien ?? this.namaPasien,
      nomorAntrean: nomorAntrean ?? this.nomorAntrean,
      puskesmas: puskesmas ?? this.puskesmas,
      poli: poli ?? this.poli,
      penjamin: penjamin ?? this.penjamin,
      tanggalKunjungan: tanggalKunjungan ?? this.tanggalKunjungan,
      jamEstimasi: jamEstimasi ?? this.jamEstimasi,
      statusKehadiran: statusKehadiran ?? this.statusKehadiran,
    );
  }
}