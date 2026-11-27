import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';
import 'chatbot_screen.dart';

class InfoTab extends StatelessWidget {
  const InfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: JastyColors.cardWarm,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: JastyColors.borderSoft),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Butuh Jawaban Cepat?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    const Text(
                      'Tanyakan jadwal poli, persyaratan BPJS, atau alur rujukan langsung ke Asisten Informasi JASTY.',
                      style: TextStyle(fontSize: 13, color: JastyColors.textMuted),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen())),
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                      label: const Text('Mulai Chat dengan Bot'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: JastyColors.orangePrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text('Informasi Layanan ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Panduan layanan Puskesmas & asisten informasi.', style: TextStyle(fontSize: 13, color: JastyColors.textMuted)),
              const SizedBox(height: 16),

              ...state.knowledgeList.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: JastyColors.borderSoft),
                  ),
                  child: ExpansionTile(
                    title: Text(item.namaLayanan, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: item.deskripsiSingkat != null
                        ? Text(item.deskripsiSingkat!, style: const TextStyle(fontSize: 12, color: JastyColors.textMuted))
                        : null,
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(item.jawaban, style: const TextStyle(fontSize: 13, height: 1.45)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}