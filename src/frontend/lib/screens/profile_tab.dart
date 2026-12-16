import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../cubits/jasty_cubit.dart';
import '../models/user_model.dart';
import '../theme/jasty_theme.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static const String _customProfilePrefix = 'jasty_custom_profile_data';

  String? _activeAccountKey;
  Map<String, String>? _customProfile;

  String _accountKeyFor(UserModel? user) {
    if (user == null) return 'guest';
    final email = user.email.trim().toLowerCase();
    return email.isNotEmpty
        ? '${_customProfilePrefix}_$email'
        : '${_customProfilePrefix}_${user.id}';
  }

  Future<void> _syncProfileForUser(UserModel? user) async {
    final key = _accountKeyFor(user);
    if (_activeAccountKey == key) return;

    _activeAccountKey = key;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);

    if (!mounted) return;
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        setState(() {
          _customProfile = decoded.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          );
        });
        return;
      }
    }

    setState(() {
      _customProfile = null;
    });
  }

  Future<void> _saveCustomProfile(UserModel? user, Map<String, String> data) async {
    final key = _accountKeyFor(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
    if (mounted) {
      setState(() {
        _activeAccountKey = key;
        _customProfile = data;
      });
    }
  }

  Future<void> _deleteCustomProfile(UserModel? user) async {
    final key = _accountKeyFor(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
    if (mounted) {
      setState(() {
        _activeAccountKey = key;
        _customProfile = null;
      });
    }
  }

  InputDecoration _styledInputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13.5,
        color: JastyColors.textMuted,
        fontWeight: FontWeight.w400,
      ),
      filled: true,
      fillColor: Colors.white,
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: JastyColors.cardWarm,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(prefixIcon, size: 18, color: JastyColors.orangeDark),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 54, minHeight: 46),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JastyColors.borderSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JastyColors.orangePrimary, width: 1.6),
      ),
    );
  }

  Widget _fieldBlock({
    required String label,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: JastyColors.textDark,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Future<void> _openProfileFormDialog({
    required BuildContext context,
    required UserModel? user,
    required String currentName,
    required String currentNik,
    required String currentEmail,
    required String currentPhone,
    required String currentFaskes,
    required String currentPenjamin,
  }) async {
    final nameCtrl = TextEditingController(text: currentName);
    final nikCtrl = TextEditingController(text: currentNik == 'Belum diisi' ? '' : currentNik);
    final emailCtrl = TextEditingController(text: currentEmail);
    final phoneCtrl = TextEditingController(text: currentPhone);
    final faskesCtrl = TextEditingController(text: currentFaskes);
    String selectedPenjamin = currentPenjamin;

    const opsiPenjamin = [
      'BPJS Kesehatan / Umum',
      'BPJS Kesehatan',
      'Pasien Umum',
    ];

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Container(
                margin: EdgeInsets.only(top: 36, bottom: bottomInset),
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: JastyColors.bgCream,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // HEADER GRADIEN ORANYE SELARAS BERANDA
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 14, 18),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            JastyColors.orangePrimary,
                            JastyColors.orangeDark,
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.edit_note_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Edit Data Diri Pasien',
                                      style: TextStyle(
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Perbarui identitas & kepesertaan layanan Puskesmas',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withValues(alpha: 0.9),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                icon: const Icon(Icons.close_rounded, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ISI FORM
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldBlock(
                              label: 'Nama Lengkap',
                              child: TextField(
                                controller: nameCtrl,
                                decoration: _styledInputDecoration(
                                  hint: 'Masukkan nama lengkap sesuai KTP',
                                  prefixIcon: Icons.person_outline_rounded,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldBlock(
                              label: 'Nomor Induk Kependudukan (NIK)',
                              child: TextField(
                                controller: nikCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _styledInputDecoration(
                                  hint: '16 digit NIK',
                                  prefixIcon: Icons.badge_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldBlock(
                              label: 'Alamat Email',
                              child: TextField(
                                controller: emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _styledInputDecoration(
                                  hint: 'nama@email.com',
                                  prefixIcon: Icons.email_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldBlock(
                              label: 'Nomor Telepon / WhatsApp',
                              child: TextField(
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: _styledInputDecoration(
                                  hint: '08xxxxxxxxxx',
                                  prefixIcon: Icons.phone_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldBlock(
                              label: 'Faskes Utama',
                              child: TextField(
                                controller: faskesCtrl,
                                decoration: _styledInputDecoration(
                                  hint: 'Nama Puskesmas / Faskes',
                                  prefixIcon: Icons.local_hospital_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldBlock(
                              label: 'Status Penjamin',
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: opsiPenjamin.map((opsi) {
                                  final isSelected = selectedPenjamin == opsi;
                                  return ChoiceChip(
                                    label: Text(opsi),
                                    selected: isSelected,
                                    onSelected: (_) {
                                      setSheetState(() => selectedPenjamin = opsi);
                                    },
                                    labelStyle: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : JastyColors.textDark,
                                    ),
                                    selectedColor: JastyColors.orangePrimary,
                                    backgroundColor: Colors.white,
                                    checkmarkColor: Colors.white,
                                    side: BorderSide(
                                      color: isSelected
                                          ? JastyColors.orangePrimary
                                          : JastyColors.borderSoft,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // TOMBOL AKSI BAWAH
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: JastyColors.borderSoft),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: JastyColors.textMuted,
                                side: const BorderSide(color: JastyColors.borderSoft),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Batal',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.pop(ctx, true),
                              icon: const Icon(Icons.check_rounded, size: 19),
                              label: const Text(
                                'Simpan Perubahan',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: JastyColors.orangePrimary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (saved == true) {
      final finalName = nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : currentName;
      final finalNik = nikCtrl.text.trim().isNotEmpty ? nikCtrl.text.trim() : currentNik;
      final finalEmail = emailCtrl.text.trim().isNotEmpty ? emailCtrl.text.trim() : currentEmail;
      final finalPhone = phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : currentPhone;
      final finalFaskes = faskesCtrl.text.trim().isNotEmpty ? faskesCtrl.text.trim() : currentFaskes;

      await _saveCustomProfile(user, {
        'name': finalName,
        'nik': finalNik,
        'email': finalEmail,
        'phone': finalPhone,
        'faskes': finalFaskes,
        'penjamin': selectedPenjamin,
      });

      if (context.mounted) {
        await context.read<JastyCubit>().updateLoggedInUser(
              name: finalName,
              nik: finalNik == 'Belum diisi' ? '' : finalNik,
              noTelepon: finalPhone,
            );
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data diri pasien berhasil diperbarui.'),
          ),
        );
      }
    }

    nameCtrl.dispose();
    nikCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    faskesCtrl.dispose();
  }

  Future<void> _confirmDeleteProfile(BuildContext context, UserModel? user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Hapus Data Diri Tersimpan?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: const Text(
          'Perubahan data diri lokal akan dihapus dan kembali ke data awal akun.',
          style: TextStyle(fontSize: 13.5, color: JastyColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: JastyColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _deleteCustomProfile(user);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data diri tersimpan berhasil dihapus.')),
        );
      }
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: const Text(
          'Anda perlu masuk kembali untuk mengakses antrean dan konsultasi dokter.',
          style: TextStyle(fontSize: 13.5, color: JastyColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: JastyColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      final cubit = context.read<JastyCubit>();

      _activeAccountKey = null;
      _customProfile = null;
      await cubit.logout();

      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
          content: Text(
            'Berhasil logout! Anda telah keluar dari akun.',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        final user = state.user;
        _syncProfileForUser(user);

        final baseName = (user?.name != null && user!.name.trim().isNotEmpty)
            ? user.name.trim()
            : 'Pasien JASTY';
        final baseEmail = (user?.email != null && user!.email.trim().isNotEmpty)
            ? user.email.trim()
            : '-';
        final baseNik = (user?.nik != null && user!.nik!.trim().isNotEmpty)
            ? user.nik!.trim()
            : 'Belum diisi';
        final basePhone = (user?.noTelepon != null && user!.noTelepon!.trim().isNotEmpty)
            ? user.noTelepon!.trim()
            : '0812-7488-9012';
        const baseFaskes = 'Puskesmas Putri Ayu, Kota Jambi';
        const basePenjamin = 'BPJS Kesehatan / Umum';

        final name = _customProfile?['name'] ?? baseName;
        final email = _customProfile?['email'] ?? baseEmail;
        final nik = _customProfile?['nik'] ?? baseNik;
        final phone = _customProfile?['phone'] ?? basePhone;
        final faskes = _customProfile?['faskes'] ?? baseFaskes;
        final penjamin = _customProfile?['penjamin'] ?? basePenjamin;

        return SafeArea(
          child: RefreshIndicator(
            color: JastyColors.orangePrimary,
            onRefresh: () => context.read<JastyCubit>().refreshDashboardData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                // HEADER HALAMAN SELARAS DENGAN HOME TAB
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Pasien',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: JastyColors.textDark,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Informasi data diri dan kepesertaan JASTY',
                            style: TextStyle(fontSize: 13, color: JastyColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // HERO CARD PROFIL (GRADIEN ORANYE SEPERTI HERO CARD ANTREAN DI BERANDA)
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        JastyColors.orangePrimary,
                        JastyColors.orangeDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: JastyColors.orangePrimary.withValues(alpha: 0.24),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -26,
                        top: -26,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 28,
                        bottom: -42,
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'AKUN PASIEN',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: 13,
                                        color: JastyColors.greenSuccess,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Terdaftar',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: JastyColors.greenSuccess,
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
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _getInitials(name),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withValues(alpha: 0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // RINGKASAN AKTIVITAS (GAYA KARTU LAYANAN DI BERANDA)
                const Padding(
                  padding: EdgeInsets.only(top: 20, bottom: 12),
                  child: Text(
                    'Ringkasan Aktivitas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: JastyColors.textDark,
                      height: 1.3,
                    ),
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        icon: Icons.confirmation_number_outlined,
                        label: 'Riwayat Antrean',
                        value: '${state.riwayatAntrean.length} Kunjungan',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        icon: Icons.medical_services_outlined,
                        label: 'Konsultasi',
                        value: '${state.konsultasiList.length} Sesi',
                      ),
                    ),
                  ],
                ),

                // DATA DIRI PASIEN
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Data Diri Pasien',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: JastyColors.textDark,
                          height: 1.3,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            onPressed: () => _openProfileFormDialog(
                              context: context,
                              user: user,
                              currentName: name,
                              currentNik: nik,
                              currentEmail: email,
                              currentPhone: phone,
                              currentFaskes: faskes,
                              currentPenjamin: penjamin,
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: JastyColors.orangeDark,
                            ),
                            label: const Text(
                              'Edit',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: JastyColors.orangeDark,
                              ),
                            ),
                          ),
                          if (_customProfile != null)
                            IconButton(
                              tooltip: 'Hapus Data Diri Tersimpan',
                              onPressed: () => _confirmDeleteProfile(context, user),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: Colors.red.shade600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: JastyColors.borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _infoRow(Icons.person_outline_rounded, 'Nama Lengkap', name),
                      const Divider(height: 20, color: JastyColors.orangeSoft),
                      _infoRow(Icons.badge_outlined, 'NIK', nik),
                      const Divider(height: 20, color: JastyColors.orangeSoft),
                      _infoRow(Icons.email_outlined, 'Email', email),
                      const Divider(height: 20, color: JastyColors.orangeSoft),
                      _infoRow(Icons.phone_outlined, 'Nomor Telepon', phone),
                      const Divider(height: 20, color: JastyColors.orangeSoft),
                      _infoRow(Icons.local_hospital_outlined, 'Faskes Utama', faskes),
                      const Divider(height: 20, color: JastyColors.orangeSoft),
                      _infoRow(Icons.health_and_safety_outlined, 'Status Penjamin', penjamin),
                    ],
                  ),
                ),

                // LAYANAN & BANTUAN
                const Padding(
                  padding: EdgeInsets.only(top: 20, bottom: 10),
                  child: Text(
                    'Layanan & Bantuan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: JastyColors.textDark,
                      height: 1.3,
                    ),
                  ),
                ),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: JastyColors.borderSoft),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: _actionTile(
                    icon: Icons.support_agent_rounded,
                    title: 'Pusat Bantuan Loket',
                    subtitle: 'Telp: (0741) 23456 • Senin–Sabtu 07.30–14.00',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Layanan Loket Puskesmas Putri Ayu: (0741) 23456'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),

                // TOMBOL KELUAR AKUN
                ElevatedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    'Keluar dari Akun',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    foregroundColor: Colors.red.shade700,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.red.shade200),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'JASTY - Smart Healthy Kota Jambi',
                    style: TextStyle(fontSize: 11, color: JastyColors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: JastyColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: JastyColors.cardWarm,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: JastyColors.orangeDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, color: JastyColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: JastyColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: JastyColors.cardWarm,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 19, color: JastyColors.orangeDark),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11.5, color: JastyColors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: JastyColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: JastyColors.cardWarm,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 20, color: JastyColors.orangeDark),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: JastyColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11.5, color: JastyColors.textMuted),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: JastyColors.textMuted),
    );
  }
}