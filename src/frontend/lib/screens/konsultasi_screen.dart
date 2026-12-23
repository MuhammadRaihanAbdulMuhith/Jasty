import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/konsultasi_cubit.dart';
import '../models/konsultasi_online_model.dart';
import '../services/konsultasi_api_service.dart';
import '../theme/jasty_theme.dart';
import '../widgets/konsultasi_status_chip.dart';
import 'konsultasi_chat_screen.dart';
import 'notifikasi_konsultasi_screen.dart';

class KonsultasiScreen extends StatelessWidget {
  const KonsultasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => KonsultasiCubit(
        KonsultasiApiService(),
      )..muatAwal(),
      child: const _KonsultasiView(),
    );
  }
}

class _KonsultasiView extends StatefulWidget {
  const _KonsultasiView();

  @override
  State<_KonsultasiView> createState() =>
      _KonsultasiViewState();
}

class _KonsultasiViewState extends State<_KonsultasiView>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  final TextEditingController _cariCtrl =
      TextEditingController();

  Timer? _timer;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _tab = TabController(length: 2, vsync: this);

    // Perbarui riwayat dan notifikasi secara berkala.
    _timer = Timer.periodic(
      const Duration(seconds: 8),
      (_) {
        if (!mounted) return;

        final cubit = context.read<KonsultasiCubit>();
        cubit.muatKonsultasi();
        cubit.muatNotifikasi();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _debounce?.cancel();
    _tab.dispose();
    _cariCtrl.dispose();
    super.dispose();
  }

  void _bukaChat(KonsultasiItem konsultasi) {
    final cubit = context.read<KonsultasiCubit>();

    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (_) => KonsultasiChatScreen(
          cubit: cubit,
          konsultasi: konsultasi,
        ),
      ),
    )
        .then((_) {
      cubit.muatKonsultasi();
      cubit.muatNotifikasi();
    });
  }

  void _bukaNotifikasi() {
    final cubit = context.read<KonsultasiCubit>();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: const NotifikasiKonsultasiScreen(),
        ),
      ),
    );
  }

  Future<void> _pilihDokter(DokterModel dokter) async {
    final cubit = context.read<KonsultasiCubit>();
    final colorScheme = Theme.of(context).colorScheme;

    final hasil = await showModalBottomSheet<KonsultasiItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (_) => _FormKeluhanSheet(
        cubit: cubit,
        dokter: dokter,
      ),
    );

    if (hasil != null && mounted) {
      await cubit.muatKonsultasi();
      _tab.animateTo(1);
      _bukaChat(hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<KonsultasiCubit, KonsultasiState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            title: Text(
              'Konsultasi Online',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: _bukaNotifikasi,
                icon: Badge(
                  isLabelVisible: state.belumDibacaNotif > 0,
                  label: Text('${state.belumDibacaNotif}'),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
            bottom: TabBar(
              controller: _tab,
              labelColor: colorScheme.primary,
              indicatorColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Cari Dokter'),
                Tab(text: 'Riwayat'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tab,
            children: [
              _tabDokter(context, state),
              _tabRiwayat(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _tabDokter(
    BuildContext context,
    KonsultasiState state,
  ) {
    final cubit = context.read<KonsultasiCubit>();

    return RefreshIndicator(
      color: JastyColors.orangePrimary,
      onRefresh: cubit.muatAwal,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      JastyColors.orangePrimary,
                      JastyColors.orangeDark,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Temukan Dokter yang Tepat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Pilih poli dan dokter, ceritakan keluhanmu, '
                      'lalu lanjutkan konsultasi melalui chat.',
                      style: TextStyle(
                        color: Colors.white,
                        height: 1.4,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Cari dokter',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _cariCtrl,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Nama dokter atau spesialisasi',
                  hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                onChanged: (value) {
                  _debounce?.cancel();

                  _debounce = Timer(
                    const Duration(milliseconds: 400),
                    () => cubit.cariKata(value),
                  );
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Pilih poli',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chipPoli(
                      'Semua',
                      state.idPoliTerpilih == null,
                      () => cubit.pilihPoli(null),
                    ),
                    ...state.poliList.map(
                      (poli) => _chipPoli(
                        poli.nama,
                        state.idPoliTerpilih == poli.id,
                        () => cubit.pilihPoli(poli.id),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Dokter tersedia',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    '${state.dokterList.length} dokter',
                    style: const TextStyle(
                      color: JastyColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              if (state.error != null)
                _pesanError(state.error!),

              if (state.isLoadingDokter)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: JastyColors.orangePrimary,
                    ),
                  ),
                )
              else if (state.dokterList.isEmpty)
                _kosong('Dokter belum tersedia.')
              else
                ...state.dokterList.map(_kartuDokter),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chipPoli(
    String label,
    bool aktif,
    VoidCallback onTap,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: aktif,
        onSelected: (_) => onTap(),
        selectedColor: colorScheme.primaryContainer,
        backgroundColor: colorScheme.surfaceContainerLow,
        side: BorderSide(
          color: aktif ? colorScheme.primary : colorScheme.outlineVariant,
        ),
        labelStyle: TextStyle(
          color: aktif
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _kartuDokter(DokterModel dokter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.medical_services_rounded,
                  color: colorScheme.onPrimaryContainer,
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dokter.nama,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dokter.spesialisasi ?? dokter.namaPoli,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      dokter.namaPoli,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 17,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 7),
              Text(
                'Jadwal praktik',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          if (dokter.jadwal.isEmpty)
            Text(
              'Jadwal belum tersedia.',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: dokter.jadwal.map((jadwal) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(
                      alpha: isDark ? 0.3 : 0.55,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  child: Text(
                    jadwal.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _pilihDokter(dokter),
              icon: const Icon(
                Icons.chat_rounded,
                size: 18,
              ),
              label: const Text(
                'Mulai Konsultasi',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabRiwayat(
    BuildContext context,
    KonsultasiState state,
  ) {
    final cubit = context.read<KonsultasiCubit>();

    return RefreshIndicator(
      color: JastyColors.orangePrimary,
      onRefresh: cubit.muatKonsultasi,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: state.konsultasiList.isEmpty
              ? ListView(
                  children: [
                    const SizedBox(height: 100),
                    _kosong('Belum ada riwayat konsultasi.'),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.konsultasiList.length,
                  itemBuilder: (context, index) {
                    final item = state.konsultasiList[index];

                    return _kartuRiwayat(item);
                  },
                ),
        ),
      ),
    );
  }

  Widget _kartuRiwayat(KonsultasiItem item) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => _bukaChat(item),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.medical_information_rounded,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.namaDokter.isEmpty
                        ? item.poli
                        : item.namaDokter,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                KonsultasiStatusChip(
                  status: item.status,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.poli,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.keluhan,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    item.dibuat,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (item.belumDibaca > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${item.belumDibaca} pesan baru',
                      style: TextStyle(
                        color: colorScheme.onErrorContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pesanError(String pesan) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        pesan,
        style: TextStyle(
          color: colorScheme.onErrorContainer,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _kosong(String pesan) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(
            Icons.medical_services_outlined,
            size: 48,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormKeluhanSheet extends StatefulWidget {
  final KonsultasiCubit cubit;
  final DokterModel dokter;

  const _FormKeluhanSheet({
    required this.cubit,
    required this.dokter,
  });

  @override
  State<_FormKeluhanSheet> createState() =>
      _FormKeluhanSheetState();
}

class _FormKeluhanSheetState
    extends State<_FormKeluhanSheet> {
  final TextEditingController _ctrl =
      TextEditingController();

  bool _kirim = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final teks = _ctrl.text.trim();

    if (teks.length < 10) {
      setState(() {
        _error = 'Tuliskan keluhan minimal 10 karakter.';
      });
      return;
    }

    setState(() {
      _kirim = true;
      _error = null;
    });

    final hasil = await widget.cubit.buatKonsultasi(
      idDokter: widget.dokter.id,
      keluhan: teks,
    );

    if (!mounted) return;

    if (hasil != null) {
      Navigator.of(context).pop(hasil);
    } else {
      setState(() {
        _kirim = false;
        _error = widget.cubit.state.error ??
            'Gagal mengirim keluhan.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dokter = widget.dokter;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Ceritakan Keluhanmu',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Konsultasi dengan ${dokter.nama}',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              dokter.namaPoli,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(
                  alpha: isDark ? 0.35 : 0.65,
                ),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Tuliskan gejala yang dirasakan dan '
                      'sejak kapan keluhan muncul.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ctrl,
              maxLines: 5,
              maxLength: 2000,
              style: TextStyle(color: colorScheme.onSurface),
              decoration: InputDecoration(
                hintText:
                    'Contoh: Saya mengalami sakit kepala sejak kemarin...',
                hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest,
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            ElevatedButton(
              onPressed: _kirim ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _kirim
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Text(
                      'Kirim Keluhan',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}