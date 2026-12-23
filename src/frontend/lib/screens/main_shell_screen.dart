import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import 'antrean_tab.dart';
import 'chatbot_screen.dart';
import 'home_tab.dart';
import 'konsultasi_screen.dart';
import 'profile_tab.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<({String label, IconData icon, IconData selectedIcon})> _destinations = [
    (label: 'Beranda', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    (label: 'Antrean', icon: Icons.confirmation_number_outlined, selectedIcon: Icons.confirmation_number_rounded),
    (label: 'Konsultasi', icon: Icons.medical_services_outlined, selectedIcon: Icons.medical_services_rounded),
    (label: 'Profile', icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded),
  ];

  void _onSelectDestination(int index, {bool closeDrawer = false}) {
    if (closeDrawer && (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
      Navigator.of(context).pop();
    }
    if (index < _destinations.length) {
      context.read<JastyCubit>().changeNavIndex(index);
    }
  }

  Widget _buildDrawer(JastyState state, {required bool isModal}) {
    final colorScheme = Theme.of(context).colorScheme;

    return NavigationDrawer(
      selectedIndex: state.navIndex,
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
      onDestinationSelected: (idx) => _onSelectDestination(idx, closeDrawer: isModal),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'JASTY',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  Text(
                    'Jambi Smart Healthy',
                    style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 6),
          child: Text(
            'MENU UTAMA',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colorScheme.onSurfaceVariant),
          ),
        ),
        ..._destinations.map(
          (d) => NavigationDrawerDestination(
            icon: Icon(d.icon, color: colorScheme.onSurfaceVariant),
            selectedIcon: Icon(d.selectedIcon, color: colorScheme.onPrimaryContainer),
            label: Text(d.label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Divider(color: colorScheme.outlineVariant),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: OutlinedButton.icon(
            onPressed: () {
              if (isModal && (_scaffoldKey.currentState?.isDrawerOpen ?? false)) {
                Navigator.of(context).pop();
              }
              context.read<JastyCubit>().logout();
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Keluar Akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error.withValues(alpha: 0.45)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        final pages = [
          const HomeTab(),
          const AntreanTab(),
          const KonsultasiScreen(),
          const ProfileTab(),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isMobile = width < 600;
            final isDesktop = width >= 1024;

            // 1. TAMPILAN DESKTOP / WEB LEBAR (>= 1024px): NavigationDrawer Permanen
            if (isDesktop) {
              return Scaffold(
                body: Row(
                  children: [
                    SizedBox(
                      width: 270,
                      child: _buildDrawer(state, isModal: false),
                    ),
                    VerticalDivider(width: 1, color: colorScheme.outlineVariant),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: IndexedStack(index: state.navIndex, children: pages),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            // 2. TAMPILAN TABLET / WEB SEDANG (600px - 1023px): NavigationRail + Modal Drawer
            if (!isMobile) {
              return Scaffold(
                key: _scaffoldKey,
                drawer: _buildDrawer(state, isModal: true),
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: state.navIndex,
                      backgroundColor: colorScheme.surface,
                      indicatorColor: colorScheme.primaryContainer,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (idx) => _onSelectDestination(idx),
                      leading: Column(
                        children: [
                          const SizedBox(height: 12),
                          IconButton(
                            tooltip: 'Buka Menu Lengkap',
                            icon: Icon(Icons.menu_rounded, color: colorScheme.onSurface),
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            heroTag: 'rail_chatbot_btn',
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            tooltip: 'Tanya Asisten JASTY',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ChatbotScreen()),
                            ),
                            child: const Icon(Icons.smart_toy_rounded),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                      destinations: _destinations
                          .map(
                            (d) => NavigationRailDestination(
                              icon: Icon(d.icon, color: colorScheme.onSurfaceVariant),
                              selectedIcon: Icon(d.selectedIcon, color: colorScheme.onPrimaryContainer),
                              label: Text(
                                d.label,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    VerticalDivider(width: 1, color: colorScheme.outlineVariant),
                    Expanded(
                      child: IndexedStack(index: state.navIndex, children: pages),
                    ),
                  ],
                ),
              );
            }

            // 3. TAMPILAN MOBILE (< 600px): NavigationBar Bawah + AppBar Menu untuk Modal Drawer
            return Scaffold(
              key: _scaffoldKey,
              drawer: _buildDrawer(state, isModal: true),
              appBar: AppBar(
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 0,
                titleSpacing: 8,
                leading: IconButton(
                  tooltip: 'Menu Utama',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                title: Row(
                  children: [
                    Text(
                      'JASTY',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              body: IndexedStack(index: state.navIndex, children: pages),
              bottomNavigationBar: NavigationBar(
                selectedIndex: state.navIndex,
                backgroundColor: colorScheme.surfaceContainerLow,
                indicatorColor: colorScheme.primaryContainer,
                onDestinationSelected: (idx) => _onSelectDestination(idx),
                destinations: _destinations
                    .map(
                      (d) => NavigationDestination(
                        icon: Icon(d.icon, color: colorScheme.onSurfaceVariant),
                        selectedIcon: Icon(d.selectedIcon, color: colorScheme.onPrimaryContainer),
                        label: d.label,
                      ),
                    )
                    .toList(),
              ),
            );
          },
        );
      },
    );
  }
}