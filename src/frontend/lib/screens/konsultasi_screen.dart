import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';

class KonsultasiScreen extends StatefulWidget {
  const KonsultasiScreen({super.key});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  String _poli = 'Poli Umum';
  final _dokterCtrl = TextEditingController(text: 'dr. Rina Marlina');
  final _keluhanCtrl = TextEditingController();

  @override
  void dispose() {
    _dokterCtrl.dispose();
    _keluhanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konsultasi Dokter', style: TextStyle(fontWeight: FontWeight.w800))),
      body: BlocBuilder<JastyCubit, JastyState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: JastyColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _poli,
                      decoration: const InputDecoration(labelText: 'Poli Tujuan', border: OutlineInputBorder()),
                      items: ['Poli Umum', 'Poli Gigi', 'Poli KIA']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) => setState(() => _poli = v ?? 'Poli Umum'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dokterCtrl,
                      decoration: const InputDecoration(labelText: 'Nama Dokter', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _keluhanCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Keluhan Anda', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              if (_keluhanCtrl.text.trim().isEmpty) return;
                              final ok = await context.read<JastyCubit>().kirimKonsultasi(
                                    poli: _poli,
                                    namaDokter: _dokterCtrl.text.trim(),
                                    keluhan: _keluhanCtrl.text.trim(),
                                  );
                              if (ok) {
                                _keluhanCtrl.clear();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JastyColors.orangePrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: const Text('Kirim Keluhan', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text('Riwayat Konsultasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              ...state.konsultasiList.map(
                (k) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: JastyColors.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${k.poli} • ${k.namaDokter}', style: const TextStyle(fontWeight: FontWeight.w700, color: JastyColors.orangeDark)),
                      const SizedBox(height: 6),
                      Text('Keluhan: ${k.keluhan}', style: const TextStyle(fontSize: 13)),
                      const Divider(height: 16),
                      Text(
                        'Tanggapan: ${k.tanggapanDokter ?? 'Menunggu tanggapan'}',
                        style: const TextStyle(fontSize: 12.5, color: JastyColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}