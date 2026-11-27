import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollCtrl.hasClients) return;
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _send([String? preset]) {
    final text = preset ?? _msgCtrl.text;
    if (text.trim().isEmpty) return;
    context.read<JastyCubit>().sendChatMessage(text);
    if (preset == null) _msgCtrl.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JastyColors.bgCream,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asisten Informasi JASTY',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Online',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: JastyColors.greenSuccess,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // DAFTAR PESAN
          Expanded(
            child: BlocConsumer<JastyCubit, JastyState>(
              listener: (context, state) {
                _scrollToBottom();
              },
              builder: (context, state) {
                final totalItems = state.messages.length + (state.isSendingChat ? 1 : 0);
                final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  itemCount: totalItems,
                  itemBuilder: (context, index) {
                    if (index == state.messages.length && state.isSendingChat) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: JastyColors.borderSoft),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: JastyColors.orangePrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Asisten sedang mengetik...',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: JastyColors.textMuted,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final m = state.messages[index];
                    final isFallback = !m.isUser && m.statusRespon == 'FALLBACK';

                    return Align(
                      alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: m.isUser ? JastyColors.cardWarm : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: m.isUser ? JastyColors.orangeSoft : JastyColors.borderSoft,
                            ),
                          ),
                          child: isFallback
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.text,
                                      style: const TextStyle(
                                        color: JastyColors.textDark,
                                        fontSize: 13.5,
                                        height: 1.45,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Kontak Loket Puskesmas Putri Ayu: (0741) 23456',
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.support_agent_rounded, size: 17),
                                        label: const Text(
                                          'Hubungi Petugas',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: JastyColors.orangeDark,
                                          side: const BorderSide(color: JastyColors.borderSoft),
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        m.waktu,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: JastyColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : IntrinsicWidth(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        m.text,
                                        style: const TextStyle(
                                          color: JastyColors.textDark,
                                          fontSize: 13.5,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          m.waktu,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: JastyColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // QUICK REPLIES DI ATAS INPUT BAR
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: ['Jadwal Poli', 'Syarat BPJS', 'Jenis Poli', 'Alur Rujukan'].map((chip) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(
                      chip,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: JastyColors.textDark,
                      ),
                    ),
                    backgroundColor: JastyColors.cardWarm,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: JastyColors.borderSoft),
                    ),
                    onPressed: () => _send(chip),
                  ),
                );
              }).toList(),
            ),
          ),

          // INPUT BAR
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: JastyColors.borderSoft)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Tulis pertanyaan layanan...',
                      hintStyle: const TextStyle(fontSize: 13, color: JastyColors.textMuted),
                      filled: true,
                      fillColor: JastyColors.bgCream,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: JastyColors.borderSoft),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: JastyColors.orangePrimary, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BlocBuilder<JastyCubit, JastyState>(
                  builder: (context, state) {
                    return IconButton.filled(
                      onPressed: state.isSendingChat ? null : () => _send(),
                      icon: const Icon(Icons.send_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: JastyColors.orangePrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(12),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}