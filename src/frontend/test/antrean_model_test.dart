import 'package:flutter_test/flutter_test.dart';
import 'package:jasty/models/antrean_model.dart';

void main() {
  test('AntreanModel parses nama_pasien from JSON', () {
    final model = AntreanModel.fromJson({
      'id_antrean': 10,
      'nama_pasien': 'Dewi Lestari',
      'nomor_antrean': 'A-016',
      'puskesmas': 'Puskesmas Putri Ayu',
      'poli': 'Umum',
      'penjamin': 'BPJS Kesehatan',
      'tanggal_kunjungan': '2026-12-10',
      'jam_estimasi': '10.00',
      'status_kehadiran': 'Belum hadir',
    });

    expect(model.idAntrean, 10);
    expect(model.namaPasien, 'Dewi Lestari');
    expect(model.nomorAntrean, 'A-016');
  });
}
