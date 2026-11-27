import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';

class AntreanTab extends StatefulWidget {
  const AntreanTab({super.key});

  @override
  State<AntreanTab> createState() => _AntreanTabState();
}

class _AntreanTabState extends State<AntreanTab> {
  String _selectedPoli = 'Umum';
  String _selectedPenjamin = 'BPJS Kesehatan';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Antrean Online',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ambil nomor antrean Puskesmas Putri Ayu secara online.',
                style: TextStyle(fontSize: 13, color: JastyColors.textMuted),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: JastyColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Ambil Nomor Antrean Baru',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPoli,
                      decoration: const InputDecoration(
                        labelText: 'Pilih Poli',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Umum', 'Gigi', 'KIA', 'Imunisasi']
                          .map((p) => DropdownMenuItem(value: p, child: Text('Poli $p')))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPoli = v ?? 'Umum'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPenjamin,
                      decoration: const InputDecoration(
                        labelText: 'Penjamin',
                        border: OutlineInputBorder(),
                      ),
                      items: ['BPJS Kesehatan', 'Umum / Mandiri']
                          .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedPenjamin = v ?? 'BPJS Kesehatan'),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              final tgl = DateTime.now().toIso8601String().split('T').first;
                              final ok = await context.read<JastyCubit>().ambilAntrean(
                                    poli: _selectedPoli,
                                    penjamin: _selectedPenjamin,
                                    tanggalKunjungan: tgl,
                                  );
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Nomor antrean berhasil diterbitkan.')),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JastyColors.orangePrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Ambil Nomor Antrean',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        );
      },
    );
  }
}