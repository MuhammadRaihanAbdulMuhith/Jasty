import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/konsultasi_cubit.dart';
import '../models/konsultasi_online_model.dart';
import 'konsultasi_chat_screen.dart';

class NotifikasiKonsultasiScreen extends StatelessWidget {
  const NotifikasiKonsultasiScreen({
    super.key,
  });

  Future<void> _buka(
    BuildContext context,
    NotifikasiModel notifikasi,
  ) async {
    final cubit = context.read<KonsultasiCubit>();

    await cubit.bacaNotifikasi(notifikasi.id);
    await cubit.muatKonsultasi();

    if (!context.mounted) return;

    final cocok = cubit.state.konsultasiList.where(
      (item) =>
          item.idKonsultasi == notifikasi.idKonsultasi,
    );

    if (cocok.isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => KonsultasiChatScreen(
            cubit: cubit,
            konsultasi: cocok.first,
          ),
        ),
      );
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
              'Notifikasi',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: colorScheme.onSurface,
              ),
            ),
            actions: [
              TextButton(
                onPressed: state.belumDibacaNotif == 0
                    ? null
                    : () {
                        context
                            .read<KonsultasiCubit>()
                            .bacaSemuaNotifikasi();
                      },
                child: Text(
                  'Tandai dibaca',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 640,
              ),
              child: state.notifikasiList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none_rounded,
                            size: 55,
                            color: colorScheme.outlineVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada notifikasi.',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(15),
                      itemCount: state.notifikasiList.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item =
                            state.notifikasiList[index];

                        return _kartuNotifikasi(
                          context,
                          item,
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _kartuNotifikasi(
    BuildContext context,
    NotifikasiModel item,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => _buka(context, item),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: item.dibaca
              ? colorScheme.surfaceContainerLow
              : colorScheme.primaryContainer.withValues(
                  alpha: isDark ? 0.28 : 0.55,
                ),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                item.dibaca
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_active_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.judul,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.isi,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.waktu,
                    style: TextStyle(
                      fontSize: 10,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!item.dibaca)
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}