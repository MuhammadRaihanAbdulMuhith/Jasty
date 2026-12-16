import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool agreedTerms = true;
  bool obscurePass = true;
  String? _successMessage;
  String? _customErrorMessage;

  final _nameCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nikCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  String _formatRegisterError(String? rawError) {
    final lower = (rawError ?? '').toLowerCase();
    if (lower.contains('already') ||
        lower.contains('taken') ||
        lower.contains('terdaftar') ||
        lower.contains('duplicate') ||
        lower.contains('unique')) {
      return 'Email sudah terdaftar! Silakan gunakan email lain atau langsung masuk menggunakan akun Anda.';
    }
    if (rawError != null && rawError.trim().isNotEmpty) {
      return rawError;
    }
    return 'Pendaftaran gagal. Pastikan seluruh data diisi dengan benar.';
  }

  Future<void> _submit() async {
    setState(() {
      _successMessage = null;
      _customErrorMessage = null;
    });
    final cubit = context.read<JastyCubit>();
    final messenger = ScaffoldMessenger.of(context);

    if (isLogin) {
      await cubit.login(_emailCtrl.text.trim(), _passCtrl.text);
      if (cubit.state.errorMessage == null && !cubit.state.isLoading) {
        const msg = 'Berhasil login! Selamat datang kembali.';
        if (mounted) {
          setState(() => _successMessage = msg);
        }
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
            content: Text(
              msg,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      }
    } else {
      if (!agreedTerms) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Centang persetujuan Syarat & Ketentuan dan Kebijakan Privasi JASTY.'),
          ),
        );
        return;
      }

      final nikVal = _nikCtrl.text.trim();
      final ok = await cubit.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        nik: nikVal.isEmpty ? null : nikVal,
        password: _passCtrl.text,
      );

      if (ok) {
        const msg = 'Registrasi berhasil! Silakan masuk menggunakan akun Anda.';
        if (mounted) {
          setState(() {
            isLogin = true;
            _passCtrl.clear();
            _successMessage = msg;
            _customErrorMessage = null;
          });
        }
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 4),
            content: Text(
              msg,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      } else {
        final errMsg = _formatRegisterError(cubit.state.errorMessage);
        if (mounted) {
          setState(() => _customErrorMessage = errMsg);
        }
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            content: Text(
              errMsg,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JastyColors.bgCream,
      body: BlocBuilder<JastyCubit, JastyState>(
        builder: (context, state) {
          final displayedError = _customErrorMessage ?? state.errorMessage;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // HEADER BRAND JASTY
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: JastyColors.orangePrimary,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'JASTY',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 30,
                              color: JastyColors.orangePrimary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Sahabat sehat, setiap saat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: JastyColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                          decoration: BoxDecoration(
                            color: JastyColors.cardWarm,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: JastyColors.borderSoft),
                          ),
                          child: const Text(
                            'LAYANAN PUSKESMAS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: JastyColors.orangeDark,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // KARTU UTAMA FORM
                      Container(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: JastyColors.borderSoft),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // SWITCHER MASUK / DAFTAR AKUN
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: JastyColors.cardWarm,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        isLogin = true;
                                        _successMessage = null;
                                        _customErrorMessage = null;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(
                                          color: isLogin ? Colors.white : Colors.transparent,
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Masuk',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                            color: isLogin
                                                ? JastyColors.orangePrimary
                                                : JastyColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        isLogin = false;
                                        _successMessage = null;
                                        _customErrorMessage = null;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        decoration: BoxDecoration(
                                          color: !isLogin ? Colors.white : Colors.transparent,
                                          borderRadius: BorderRadius.circular(11),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Daftar Akun',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                            color: !isLogin
                                                ? JastyColors.orangePrimary
                                                : JastyColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            // KOTAK NOTIFIKASI BERHASIL LOGIN / REGISTRASI
                            if (_successMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFA7F3D0)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF059669),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _successMessage!,
                                        style: const TextStyle(
                                          color: Color(0xFF065F46),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            if (isLogin) ...[
                              const Text(
                                'Selamat datang kembali',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: JastyColors.textDark,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Masuk untuk mengakses layanan kesehatan.',
                                style: TextStyle(fontSize: 13.5, color: JastyColors.textMuted),
                              ),
                              const SizedBox(height: 20),

                              const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(fontSize: 14, color: JastyColors.textDark),
                                decoration: _inputDeco(
                                  hint: 'Masukkan email anda',
                                  icon: Icons.mail_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 16),

                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _passCtrl,
                                obscureText: obscurePass,
                                onSubmitted: (_) => _submit(),
                                style: const TextStyle(fontSize: 14, color: JastyColors.textDark),
                                decoration: _inputDeco(
                                  hint: 'Masukkan password',
                                  icon: Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePass
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: JastyColors.textMuted,
                                    ),
                                    onPressed: () => setState(() => obscurePass = !obscurePass),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Silakan hubungi loket Puskesmas Putri Ayu untuk reset kata sandi.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Lupa password?',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: JastyColors.orangePrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Mulai langkah sehat Anda',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: JastyColors.textDark,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Buat akun untuk layanan yang lebih mudah.',
                                style: TextStyle(fontSize: 13.5, color: JastyColors.textMuted),
                              ),
                              const SizedBox(height: 20),

                              const Text(
                                'Nama lengkap',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _nameCtrl,
                                textCapitalization: TextCapitalization.words,
                                style: const TextStyle(fontSize: 14, color: JastyColors.textDark),
                                decoration: _inputDeco(
                                  hint: 'Masukkan nama anda',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 16),

                              const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(fontSize: 14, color: JastyColors.textDark),
                                decoration: _inputDeco(
                                  hint: 'Masukkan email anda',
                                  icon: Icons.mail_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 16),

                              const Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _passCtrl,
                                obscureText: obscurePass,
                                onSubmitted: (_) => _submit(),
                                style: const TextStyle(fontSize: 14, color: JastyColors.textDark),
                                decoration: _inputDeco(
                                  hint: 'Minimal 8 karakter',
                                  icon: Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePass
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                      color: JastyColors.textMuted,
                                    ),
                                    onPressed: () => setState(() => obscurePass = !obscurePass),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: agreedTerms,
                                      activeColor: JastyColors.orangePrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: (v) => setState(() => agreedTerms = v ?? false),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() => agreedTerms = !agreedTerms),
                                      child: const Text(
                                        'Saya menyetujui Syarat & Ketentuan dan Kebijakan Privasi JASTY.',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: JastyColors.textMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            // KOTAK PERINGATAN ERROR (TERMASUK EMAIL SUDAH TERDAFTAR)
                            if (displayedError != null) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFFECACA)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      color: Color(0xFFDC2626),
                                      size: 19,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        displayedError,
                                        style: const TextStyle(
                                          color: Color(0xFF991B1B),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                onPressed: state.isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: JastyColors.orangePrimary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: state.isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        isLogin ? 'Masuk ke JASTY' : 'Daftar Akun',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                              ),
                            ),

                            if (isLogin) ...[
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Belum punya akun? ',
                                    style: TextStyle(fontSize: 13, color: JastyColors.textMuted),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      isLogin = false;
                                      _successMessage = null;
                                      _customErrorMessage = null;
                                    }),
                                    child: const Text(
                                      'Daftar Sekarang',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: JastyColors.orangePrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),
                      if (isLogin)
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 15,
                              color: JastyColors.textMuted,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Data Anda aman dan terlindungi',
                              style: TextStyle(fontSize: 12.5, color: JastyColors.textMuted),
                            ),
                          ],
                        )
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Sudah punya akun? ',
                              style: TextStyle(fontSize: 13, color: JastyColors.textMuted),
                            ),
                            GestureDetector(
                              onTap: () => setState(() {
                                isLogin = true;
                                _successMessage = null;
                                _customErrorMessage = null;
                              }),
                              child: const Text(
                                'Masuk',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: JastyColors.orangePrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDeco({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: JastyColors.textMuted),
      prefixIcon: Icon(icon, size: 20, color: JastyColors.textMuted),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JastyColors.borderSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: JastyColors.orangePrimary, width: 1.5),
      ),
    );
  }
}