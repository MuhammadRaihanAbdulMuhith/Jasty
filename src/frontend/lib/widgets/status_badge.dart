import 'package:flutter/material.dart';
import '../theme/jasty_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  ({Color bg, Color fg}) _colorsFor(String rawStatus) {
    final normalized = rawStatus.trim().toLowerCase();
    if (normalized == 'hadir' || normalized == 'selesai') {
      return (
        bg: const Color(0xFFECFDF5),
        fg: const Color(0xFF0F766E),
      );
    }
    if (normalized == 'tidak hadir' ||
        normalized == 'batal' ||
        normalized == 'dibatalkan') {
      return (
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFFB91C1C),
      );
    }
    return (
      bg: JastyColors.orangeSoft,
      fg: JastyColors.orangeDark,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _colorsFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: palette.fg,
        ),
      ),
    );
  }
}