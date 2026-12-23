import 'dart:async';

import 'package:flutter/material.dart';

import '../cubits/konsultasi_cubit.dart';
import '../models/konsultasi_online_model.dart';
import '../theme/jasty_theme.dart';
import '../widgets/konsultasi_status_chip.dart';

class KonsultasiChatScreen extends StatefulWidget {
  final KonsultasiCubit cubit;
  final KonsultasiItem konsultasi;

  const KonsultasiChatScreen({
    super.key,
    required this.cubit,
    required this.konsultasi,
  });

  @override
  State<KonsultasiChatScreen> createState() =>
      _KonsultasiChatScreenState();
}

class _KonsultasiChatScreenState
    extends State<KonsultasiChatScreen> {
  final TextEditingController _ctrl =
      TextEditingController();

  final ScrollController _scroll =
      ScrollController();

  final List<PesanModel> _pesan = [];

  Timer? _timer;

  bool _loading = true;
  bool _polling = false;
  bool _mengirim = false;

  int _lastId = 0;

  String? _error;
  late String _status;
  String? _tanggapan;

  @override
  void initState() {
    super.initState();

    _status = widget.konsultasi.status;
    _tanggapan = widget.konsultasi.tanggapanDokter;

    _muat();

    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _muat(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _gabungPesan(List<PesanModel> pesanBaru) {
    bool adaPesanBaru = false;

    for (final pesan in pesanBaru) {
      if (pesan.idPesan > _lastId) {
        _pesan.add(pesan);
        _lastId = pesan.idPesan;
        adaPesanBaru = true;
      }
    }

    if (adaPesanBaru) {
      _keBawah();
    }
  }

  void _keBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;

      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _muat() async {
    if (_polling) return;

    _polling = true;

    try {
      final hasil = await widget.cubit.ambilPesan(
        widget.konsultasi.idKonsultasi,
        _lastId,
      );

      if (!mounted) return;

      setState(() {
        _gabungPesan(hasil.pesan);
        _status = hasil.status;
        _tanggapan = hasil.tanggapan;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (mounted && _loading) {
        setState(() {
          _loading = false;
          _error = error
              .toString()
              .replaceFirst('Exception: ', '');
        });
      }
    } finally {
      _polling = false;
    }
  }

  Future<void> _kirim() async {
    final teks = _ctrl.text.trim();

    if (teks.isEmpty || _mengirim) return;

    setState(() {
      _mengirim = true;
    });

    try {
      final pesan = await widget.cubit.kirimPesan(
        widget.konsultasi.idKonsultasi,
        teks,
      );

      if (!mounted) return;

      setState(() {
        _gabungPesan([pesan]);
        _ctrl.clear();
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _mengirim = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final konsultasi = widget.konsultasi;
    final selesai = _status.toLowerCase() == 'selesai';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0.5,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              konsultasi.namaDokter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              konsultasi.poli,
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: KonsultasiStatusChip(
                status: _status,
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              if (konsultasi.kategoriKeluhan != null)
                Container(
                  width: double.infinity,
                  color: colorScheme.primaryContainer.withValues(
                    alpha: isDark ? 0.3 : 0.6,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Text(
                    'Kategori keluhan: '
                    '${konsultasi.kategoriKeluhan}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),

              if (_tanggapan != null &&
                  _tanggapan!.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(
                    12,
                    10,
                    12,
                    0,
                  ),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF064E3B)
                        : JastyColors.greenBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            color: isDark
                                ? const Color(0xFF34D399)
                                : JastyColors.greenSuccess,
                            size: 17,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Tanggapan Dokter',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF34D399)
                                  : JastyColors.greenSuccess,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _tanggapan!,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark
                              ? const Color(0xFFD1FAE5)
                              : colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: _isiChat(),
              ),

              _inputBar(selesai),
            ],
          ),
        ),
      ),
    );
  }

  Widget _isiChat() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: JastyColors.orangePrimary,
        ),
      );
    }

    if (_error != null && _pesan.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 42,
                color: JastyColors.textMuted,
              ),
              const SizedBox(height: 10),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _muat,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pesan.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 45,
                color: JastyColors.orangePrimary,
              ),
              SizedBox(height: 12),
              Text(
                'Belum ada pesan.',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Mulai percakapan dengan mengirim pesan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: JastyColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(15),
      itemCount: _pesan.length,
      itemBuilder: (context, index) {
        return _gelembung(_pesan[index]);
      },
    );
  }

  Widget _gelembung(PesanModel pesan) {
    final saya = pesan.dariPasien;
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: saya
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: saya
              ? colorScheme.primary
              : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(saya ? 17 : 5),
            bottomRight: Radius.circular(saya ? 5 : 17),
          ),
          border: saya
              ? null
              : Border.all(
                  color: colorScheme.outlineVariant,
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!saya)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  pesan.nama,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            Text(
              pesan.isi,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: saya
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 5),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                pesan.waktu,
                style: TextStyle(
                  fontSize: 9,
                  color: saya
                      ? colorScheme.onPrimary.withValues(alpha: 0.78)
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBar(bool selesai) {
    final colorScheme = Theme.of(context).colorScheme;

    if (selesai) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        color: colorScheme.surfaceContainerHighest,
        child: Text(
          'Konsultasi ini telah selesai.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        color: colorScheme.surface,
        padding: const EdgeInsets.fromLTRB(
          12,
          9,
          12,
          10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                minLines: 1,
                maxLines: 4,
                style: TextStyle(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Tulis pesan...',
                  hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            CircleAvatar(
              backgroundColor: colorScheme.primary,
              child: IconButton(
                onPressed: _mengirim ? null : _kirim,
                icon: Icon(
                  Icons.send_rounded,
                  color: colorScheme.onPrimary,
                  size: 19,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}