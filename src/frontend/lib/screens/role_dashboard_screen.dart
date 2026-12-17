import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';

class RoleDashboardScreen extends StatefulWidget {
  final String role;

  const RoleDashboardScreen({
    super.key,
    required this.role,
  });

  @override
  State<RoleDashboardScreen> createState() =>
      _RoleDashboardScreenState();
}

class _RoleDashboardScreenState
    extends State<RoleDashboardScreen> {
  int _index = 0;

  bool get _isDoctor => widget.role == 'dokter';

  List<_RoleDestination> get _destinations => _isDoctor
      ? const [
          _RoleDestination(
            'Beranda',
            Icons.grid_view_rounded,
          ),
          _RoleDestination(
            'Konsultasi',
            Icons.medical_services_outlined,
          ),
          _RoleDestination(
            'Riwayat',
            Icons.history_rounded,
          ),
          _RoleDestination(
            'Profil',
            Icons.person_outline_rounded,
          ),
        ]
      : const [
          _RoleDestination(
            'Beranda',
            Icons.grid_view_rounded,
          ),
          _RoleDestination(
            'Dokter',
            Icons.people_alt_outlined,
          ),
          _RoleDestination(
            'Poli',
            Icons.local_hospital_outlined,
          ),
          _RoleDestination(
            'Jadwal',
            Icons.calendar_month_outlined,
          ),
          _RoleDestination(
            'Konsultasi',
            Icons.medical_services_outlined,
          ),
          _RoleDestination(
            'Profil',
            Icons.person_outline_rounded,
          ),
        ];

  @override
  Widget build(BuildContext context) {
    if (widget.role == 'unknown') {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 54,
                    color: JastyColors.orangePrimary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Role akun belum dikenali',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: JastyColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aplikasi hanya membuka dashboard untuk role resmi pasien, dokter, atau petugas dari backend.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: JastyColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      context.read<JastyCubit>().logout();
                    },
                    child: const Text('Keluar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        final user = state.user;

        return Scaffold(
          backgroundColor: JastyColors.bgCream,
          appBar: AppBar(
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: JastyColors.orangePrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'JASTY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: JastyColors.orangePrimary,
                    letterSpacing: .3,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Keluar akun',
                onPressed: () {
                  context.read<JastyCubit>().logout();
                },
                icon: const Icon(Icons.logout_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: IndexedStack(
              index: _index,
              children: [
                _overview(user?.name ?? 'Pengguna'),

                if (_isDoctor) ...[
                  _unavailablePage(
                    'Konsultasi masuk',
                    'API daftar konsultasi khusus dokter belum tersedia pada backend saat ini.',
                  ),
                  _unavailablePage(
                    'Riwayat konsultasi',
                    'API riwayat konsultasi dokter belum tersedia. Data pasien tidak akan ditampilkan dari endpoint pasien.',
                  ),
                ] else ...[
                  _unavailablePage(
                    'Manajemen dokter',
                    'API daftar, detail, tambah, dan ubah data dokter belum tersedia pada kontrak API yang disertakan.',
                  ),
                  _unavailablePage(
                    'Manajemen poli',
                    'API daftar, tambah, dan ubah data poli belum tersedia pada kontrak API yang disertakan.',
                  ),
                  _unavailablePage(
                    'Manajemen jadwal',
                    'API jadwal praktik dokter belum tersedia pada kontrak API yang disertakan.',
                  ),
                  _unavailablePage(
                    'Pemantauan konsultasi',
                    'API konsultasi untuk petugas belum tersedia pada kontrak API yang disertakan.',
                  ),
                ],

                _profile(
                  user?.name ?? 'Pengguna',
                  user?.email ?? '',
                  widget.role,
                ),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) {
              setState(() {
                _index = value;
              });
            },
            backgroundColor: Colors.white,
            indicatorColor: JastyColors.orangeSoft,
            destinations: _destinations
                .map(
                  (d) => NavigationDestination(
                    icon: Icon(d.icon),
                    label: d.label,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _overview(String name) {
    final title = _isDoctor
        ? 'Ruang praktik digital'
        : 'Pusat operasional';

    final subtitle = _isDoctor
        ? 'Kelola aktivitas konsultasi pasien melalui JASTY.'
        : 'Pantau layanan kesehatan dan administrasi JASTY.';

    final metrics = _isDoctor
        ? const [
            ('Konsultasi masuk', Icons.inbox_outlined),
            ('Berlangsung', Icons.chat_bubble_outline),
            ('Selesai', Icons.task_alt_rounded),
          ]
        : const [
            ('Dokter', Icons.medical_information_outlined),
            ('Poli', Icons.local_hospital_outlined),
            ('Jadwal', Icons.calendar_month_outlined),
            ('Konsultasi', Icons.assignment_outlined),
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Halo, ${name.split(' ').first} 👋',
          style: const TextStyle(
            fontSize: 14,
            color: JastyColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: JastyColors.textDark,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: JastyColors.textMuted,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 20),

        // Banner dashboard
        Container(
          padding: const EdgeInsets.all(18),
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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isDoctor
                          ? 'Dashboard Dokter'
                          : 'Dashboard Petugas',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Satu platform untuk layanan yang lebih terhubung.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _isDoctor
                    ? Icons.medical_services_rounded
                    : Icons.health_and_safety_rounded,
                color: Colors.white.withValues(alpha: .9),
                size: 46,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Ringkasan aktivitas',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: JastyColors.textDark,
          ),
        ),

        const SizedBox(height: 12),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: metrics.length == 3 ? 3 : 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio:
                metrics.length == 3 ? .92 : 1.55,
          ),
          itemBuilder: (context, index) {
            return Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: JastyColors.borderSoft.withValues(
                    alpha: .7,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    metrics[index].$2,
                    color: JastyColors.orangePrimary,
                    size: 22,
                  ),
                  Text(
                    metrics[index].$1,
                    style: const TextStyle(
                      fontSize: 11,
                      color: JastyColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Menunggu API',
                    style: TextStyle(
                      fontSize: 11,
                      color: JastyColors.orangeDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        _notice(
          'Data belum tersambung',
          'Angka ringkasan tidak diisi dengan data contoh. Backend saat ini belum menyediakan endpoint khusus ${_isDoctor ? 'dokter' : 'petugas'} untuk memuat data tersebut.',
        ),

        const SizedBox(height: 20),

        const Text(
          'Aktivitas terbaru',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: JastyColors.textDark,
          ),
        ),

        const SizedBox(height: 10),

        _notice(
          'Belum ada aktivitas yang dapat dimuat',
          'Aktivitas akan tampil setelah API sesuai role tersedia.',
        ),
      ],
    );
  }

  Widget _unavailablePage(
    String title,
    String detail,
  ) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: JastyColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Fitur disiapkan pada aplikasi mobile.',
          style: TextStyle(
            color: JastyColors.textMuted,
          ),
        ),
        const SizedBox(height: 18),
        _notice(
          'Menunggu dukungan API backend',
          detail,
        ),
      ],
    );
  }

  Widget _profile(
    String name,
    String email,
    String role,
  ) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Profil akun',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: JastyColors.textDark,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: JastyColors.borderSoft,
            ),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: JastyColors.orangeSoft,
                child: Icon(
                  _isDoctor
                      ? Icons.medical_services_rounded
                      : Icons.badge_outlined,
                  color: JastyColors.orangeDark,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: JastyColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: const TextStyle(
                  fontSize: 12,
                  color: JastyColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: JastyColors.orangeSoft,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  role.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    color: JastyColors.orangeDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () {
            context.read<JastyCubit>().logout();
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar akun'),
          style: OutlinedButton.styleFrom(
            foregroundColor: JastyColors.orangeDark,
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(
              color: JastyColors.borderSoft,
            ),
          ),
        ),
      ],
    );
  }

  Widget _notice(
    String title,
    String detail,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: JastyColors.borderSoft,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: JastyColors.orangeDark,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: JastyColors.textDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: JastyColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleDestination {
  final String label;
  final IconData icon;

  const _RoleDestination(
    this.label,
    this.icon,
  );
}