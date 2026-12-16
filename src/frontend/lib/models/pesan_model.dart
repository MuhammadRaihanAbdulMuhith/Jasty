class PesanKonsultasiModel {
  final int id;
  final String peran; // 'pasien' | 'nakes'
  final String isi;
  final String waktu;

  PesanKonsultasiModel({
    required this.id,
    required this.peran,
    required this.isi,
    required this.waktu,
  });

  bool get dariPasien => peran == 'pasien';

  factory PesanKonsultasiModel.fromJson(Map<String, dynamic> json) {
    final t = DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal();
    final waktu = t == null
        ? ''
        : '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';
    return PesanKonsultasiModel(
      id: json['id_pesan'] ?? 0,
      peran: json['peran'] ?? 'pasien',
      isi: json['isi_pesan'] ?? '',
      waktu: waktu,
    );
  }
}