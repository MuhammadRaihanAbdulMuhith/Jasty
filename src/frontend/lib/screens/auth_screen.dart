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

  Future<void> _submit() async {
    final cubit = context.read<JastyCubit>();
    if (isLogin) {
      await cubit.login(_emailCtrl.text.trim(), _passCtrl.text);
    } else {
      if (!agreedTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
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
      if (!mounted) return;
      if (ok) {
        setState(() {
          isLogin = true;
          _passCtrl.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pendaftaran berhasil! Silakan masuk menggunakan akun Anda.'),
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
                                      onTap: () => setState(() => isLogin = true),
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
                                      onTap: () => setState(() => isLogin = false),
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
                            const SizedBox(height: 22),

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

                            if (state.errorMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(
                                  state.errorMessage!,
                                  style: const TextStyle(color: Colors.red, fontSize: 12),
                                ),
                              ),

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
                                    onTap: () => setState(() => isLogin = false),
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
                              onTap: () => setState(() => isLogin = true),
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