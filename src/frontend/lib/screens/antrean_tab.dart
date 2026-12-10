import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../models/antrean_model.dart';
import '../theme/jasty_theme.dart';

class AntreanTab extends StatefulWidget {
  const AntreanTab({super.key});

  @override
  State<AntreanTab> createState() => _AntreanTabState();
}

class _AntreanTabState extends State<AntreanTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nikController = TextEditingController();
  final _addressController = TextEditingController();

  int _step = 0;
  int? _dismissedAntreanId;
  bool _profilePrefilled = false;
  String _selectedPuskesmas = 'Puskesmas Putri Ayu';
  String _selectedPoli = 'Umum';
  String _selectedPenjamin = 'BPJS Kesehatan';

  static const _puskesmasList = [
    'Puskesmas Putri Ayu',
    'Puskesmas Pakuan Baru',
    'Puskesmas Talang Bakung',
  ];

  static const _polis = <({String name, String description})>[
    (name: 'Umum', description: 'Pemeriksaan dan keluhan kesehatan umum'),
    (name: 'Gigi', description: 'Pemeriksaan kesehatan gigi dan mulut'),
    (name: 'KIA', description: 'Pelayanan kesehatan ibu dan anak'),
    (name: 'Imunisasi', description: 'Layanan imunisasi'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _nikController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _prefillProfile(JastyState state) {
    if (_profilePrefilled || state.user == null) return;
    _profilePrefilled = true;
    _nameController.text = state.user!.name;
    _phoneController.text = state.user!.noTelepon ?? '';
    _nikController.text = state.user!.nik ?? '';
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: JastyColors.textMuted),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: JastyColors.borderSoft),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: JastyColors.orangeDark, width: 1.4),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(11),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.4),
    ),
  );

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          validator: validator,
          decoration: _inputDecoration(hint),
        ),
      ],
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEFE6DF)),
      ),
      child: child,
    );
  }

  Widget _stepProgress({int? currentStep}) {
    final activeStep = currentStep ?? _step;
    return Row(
      children: List.generate(3, (index) {
        return Expanded(
          child: Container(
            height: 3,
            margin: EdgeInsets.only(right: index == 2 ? 0 : 5),
            decoration: BoxDecoration(
              color: index <= activeStep
                  ? JastyColors.orangeDark
                  : const Color(0xFFEFE6DF),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }

  Widget _pageIntro({
    required String stepLabel,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          stepLabel.toUpperCase(),
          style: const TextStyle(
            color: JastyColors.orangeDark,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: JastyColors.textMuted,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: JastyColors.orangeDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: JastyColors.orangeDark.withValues(
            alpha: 0.55,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
      ),
    );
  }

  Widget _registrationForm(JastyState state) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _pageIntro(
            stepLabel: 'Langkah 1 dari 3',
            title: 'Mulai dari data diri.',
            subtitle: 'Lengkapi data Anda untuk pendaftaran kunjungan.',
          ),
          const SizedBox(height: 12),
          _stepProgress(),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle(number: '01', title: 'Data diri'),
                const SizedBox(height: 14),
                _field(
                  label: 'Nama lengkap',
                  hint: 'Nama sesuai KTP',
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nama lengkap wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                _field(
                  label: 'Nomor HP',
                  hint: 'Contoh: 081234567890',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Nomor HP wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Gunakan nomor yang aktif dan dapat dihubungi.',
                  style: TextStyle(fontSize: 10, color: JastyColors.textMuted),
                ),
                const SizedBox(height: 12),
                _field(
                  label: 'NIK',
                  hint: 'Masukkan 16 digit NIK',
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) =>
                      value == null || value.trim().length != 16
                      ? 'NIK harus terdiri dari 16 digit.'
                      : null,
                ),
                const SizedBox(height: 4),
                const Text(
                  'NIK dapat dilihat pada KTP atau Kartu Keluarga.',
                  style: TextStyle(fontSize: 10, color: JastyColors.textMuted),
                ),
                const SizedBox(height: 12),
                _field(
                  label: 'Alamat',
                  hint: 'Jalan, nomor rumah, RT/RW, kelurahan',
                  controller: _addressController,
                  maxLines: 2,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Alamat wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 18),
                _primaryButton(
                  label: 'Lanjut ke tujuan',
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      setState(() => _step = 1);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Periksa kembali data sebelum melanjutkan.',
              style: TextStyle(fontSize: 10, color: JastyColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _poliOption(({String name, String description}) poli) {
    final selected = _selectedPoli == poli.name;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedPoli = poli.name),
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF1E8) : Colors.white,
            border: Border.all(
              color: selected
                  ? JastyColors.orangeDark
                  : const Color(0xFFEFE6DF),
            ),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 19,
                color: selected
                    ? JastyColors.orangeDark
                    : const Color(0xFFB8B0AA),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Poli ${poli.name}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      poli.description,
                      style: const TextStyle(
                        fontSize: 10,
                        color: JastyColors.textMuted,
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
  }

  Future<void> _submitQueue() async {
    final cubit = context.read<JastyCubit>();
    final ok = await cubit.ambilAntrean(
      namaPasien: _nameController.text.trim(),
      puskesmas: _selectedPuskesmas,
      poli: _selectedPoli,
      penjamin: _selectedPenjamin,
      tanggalKunjungan: DateTime.now().toIso8601String().split('T').first,
    );
    if (!mounted) return;
    if (ok) {
      final ticket = cubit.state.antreanAktif;
      if (ticket != null) {
        setState(() {
          _step = 2;
          _dismissedAntreanId = null;
        });
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Antrean berhasil dibuat, tetapi tiket belum dapat dimuat.',
          ),
        ),
      );
      return;
    }

    final message = cubit.state.errorMessage ?? 'Gagal menerbitkan antrean.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _destinationForm(JastyState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pageIntro(
          stepLabel: 'Langkah 2 dari 3',
          title: 'Pilih tujuan kunjungan.',
          subtitle: 'Tentukan puskesmas dan poli yang ingin Anda kunjungi.',
        ),
        const SizedBox(height: 12),
        _stepProgress(),
        const SizedBox(height: 16),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Puskesmas tujuan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: _selectedPuskesmas,
                decoration: _inputDecoration('Pilih puskesmas'),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                items: _puskesmasList
                    .map(
                      (puskesmas) => DropdownMenuItem(
                        value: puskesmas,
                        child: Text(
                          puskesmas,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPuskesmas = value);
                  }
                },
              ),
              const SizedBox(height: 5),
              const Text(
                'Pilih puskesmas tempat Anda akan melakukan kunjungan.',
                style: TextStyle(fontSize: 10, color: JastyColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih poli',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${_polis.length} pilihan',
                    style: const TextStyle(
                      fontSize: 10,
                      color: JastyColors.textMuted,
                    ),
                  ),
                ],
              ),
              ..._polis.map(_poliOption),
              const SizedBox(height: 14),
              const Text(
                'Penjamin',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                initialValue: _selectedPenjamin,
                decoration: _inputDecoration('Pilih penjamin'),
                items: const [
                  DropdownMenuItem(
                    value: 'BPJS Kesehatan',
                    child: Text(
                      'BPJS Kesehatan',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Umum / Mandiri',
                    child: Text(
                      'Umum / Mandiri',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedPenjamin = value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1E8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sesuai kebutuhan Anda',
                style: TextStyle(
                  fontSize: 11,
                  color: JastyColors.orangeDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Pastikan poli dan penjamin yang dipilih sesuai dengan kebutuhan layanan Anda.',
                style: TextStyle(
                  fontSize: 10,
                  color: JastyColors.textMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _primaryButton(
          label: state.isLoading
              ? 'Menerbitkan antrean...'
              : 'Terbitkan tiket antrean',
          loading: state.isLoading,
          onPressed: state.isLoading ? null : _submitQueue,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _step = 0),
            child: const Text(
              'Kembali ke data diri',
              style: TextStyle(fontSize: 11, color: JastyColors.textMuted),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _ticketDetail({
    required IconData icon,
    required String title,
    required String detail,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: JastyColors.orangeDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: JastyColors.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelQueue(AntreanModel antrean) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan antrean?'),
        content: const Text(
          'Tiket antrean ini akan dibatalkan dan tidak dapat digunakan untuk kunjungan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (shouldCancel != true || !mounted) return;

    try {
      await context.read<JastyCubit>().batalkanAntrean(antrean.idAntrean);
      if (!mounted) return;
      _resetEntryForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Antrean berhasil dibatalkan.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membatalkan antrean: $error')),
      );
    }
  }

  void _resetEntryForm({int? dismissedAntreanId}) {
    setState(() {
      _step = 0;
      _dismissedAntreanId = dismissedAntreanId;
      _nameController.clear();
      _phoneController.clear();
      _nikController.clear();
      _addressController.clear();
      _selectedPuskesmas = _puskesmasList.first;
      _selectedPoli = 'Umum';
      _selectedPenjamin = 'BPJS Kesehatan';
    });
  }

  Widget _ticket(AntreanModel antrean, JastyState state) {
    final status = antrean.statusKehadiran.toLowerCase() == 'hadir'
        ? 'Sudah check-in'
        : 'Menunggu giliran';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepProgress(currentStep: 2),
        const SizedBox(height: 10),
        _card(
          padding: const EdgeInsets.fromLTRB(17, 18, 17, 15),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.circle,
                      size: 7,
                      color: JastyColors.orangeDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: const TextStyle(
                        color: JastyColors.orangeDark,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Nomor antrean Anda',
                style: TextStyle(fontSize: 11, color: JastyColors.textMuted),
              ),
              const SizedBox(height: 3),
              Text(
                antrean.nomorAntrean,
                style: const TextStyle(
                  fontSize: 44,
                  height: 1.1,
                  color: JastyColors.orangeDark,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Poli ${antrean.poli}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                antrean.puskesmas,
                style: const TextStyle(
                  fontSize: 11,
                  color: JastyColors.textMuted,
                ),
              ),
              const SizedBox(height: 17),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF9F4),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'ESTIMASI GILIRAN',
                            style: TextStyle(
                              fontSize: 9,
                              color: JastyColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            antrean.jamEstimasi,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 34,
                      color: const Color(0xFFEFE6DF),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'PENJAMIN',
                            style: TextStyle(
                              fontSize: 9,
                              color: JastyColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            antrean.penjamin,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Detail kunjungan',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        _card(
          child: Column(
            children: [
              _ticketDetail(
                icon: Icons.calendar_month_outlined,
                title: 'Tanggal kunjungan',
                detail: _formatDate(antrean.tanggalKunjungan),
              ),
              const Divider(height: 1, color: Color(0xFFEFE6DF)),
              _ticketDetail(
                icon: Icons.location_on_outlined,
                title: 'Lokasi',
                detail: antrean.puskesmas,
              ),
              const Divider(height: 1, color: Color(0xFFEFE6DF)),
              _ticketDetail(
                icon: Icons.person_outline_rounded,
                title: 'Nama pasien',
                detail: antrean.namaPasien != null &&
                        antrean.namaPasien!.trim().isNotEmpty
                    ? antrean.namaPasien!.trim()
                    : _nameController.text.trim().isNotEmpty
                    ? _nameController.text.trim()
                    : state.user?.name ?? 'Pengguna',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Row(
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 16,
              color: JastyColors.orangeDark,
            ),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'Datang 10 menit sebelum estimasi giliran Anda.',
                style: TextStyle(fontSize: 10, color: JastyColors.textMuted),
              ),
            ),
          ],
        ),
        Center(
          child: TextButton(
            onPressed: state.isLoading ? null : () => _cancelQueue(antrean),
            child: const Text(
              'Batalkan antrean',
              style: TextStyle(
                fontSize: 11,
                color: JastyColors.orangeDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: state.isLoading
                ? null
                : () => _resetEntryForm(dismissedAntreanId: antrean.idAntrean),
            child: const Text(
              'Kembali ke antrean awal',
              style: TextStyle(
                fontSize: 11,
                color: JastyColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        _prefillProfile(state);
        final antrean = state.antreanAktif;
        final visibleAntrean = antrean != null &&
                antrean.idAntrean != _dismissedAntreanId
            ? antrean
            : null;
        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                children: [
                  if (visibleAntrean != null)
                    _ticket(visibleAntrean, state)
                  else ...[
                    _step == 0
                        ? _registrationForm(state)
                        : _destinationForm(state),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 11,
            color: JastyColors.orangeDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
