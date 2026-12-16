import 'package:flutter/material.dart';

class KonsultasiStatusChip extends StatelessWidget {
  final String status;

  const KonsultasiStatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    late final Color background;
    late final Color foreground;

    switch (status.toLowerCase()) {
      case 'diproses':
        background = const Color(0xFFDBEAFE);
        foreground = const Color(0xFF2563EB);
        break;

      case 'selesai':
        background = const Color(0xFFDCFCE7);
        foreground = const Color(0xFF16A34A);
        break;

      default:
        background = const Color(0xFFFFEDD5);
        foreground = const Color(0xFFEA580C);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: foreground,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}