class KnowledgeModel {
  final int idIntent;
  final String kodeIntent;
  final String namaLayanan;
  final String? deskripsiSingkat;
  final String jawaban;

  KnowledgeModel({
    required this.idIntent,
    required this.kodeIntent,
    required this.namaLayanan,
    this.deskripsiSingkat,
    required this.jawaban,
  });

  factory KnowledgeModel.fromJson(Map<String, dynamic> json) => KnowledgeModel(
        idIntent: json['id_intent'] ?? 0,
        kodeIntent: json['kode_intent'] ?? '',
        namaLayanan: json['nama_layanan'] ?? '',
        deskripsiSingkat: json['deskripsi_singkat'],
        jawaban: json['jawaban'] ?? '',
      );
}