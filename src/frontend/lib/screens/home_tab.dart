import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/jasty_cubit.dart';
import '../theme/jasty_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/theme_toggle_button.dart';
import 'chatbot_screen.dart';
import 'konsultasi_screen.dart';
import 'info_tab.dart';

class _BeritaKesehatan {
  final String kategori;
  final String judul;
  final String tanggal;
  final String ringkasan;
  final String isiLengkap;
  final String imageUrl;
  final IconData icon;

  const _BeritaKesehatan({
    required this.kategori,
    required this.judul,
    required this.tanggal,
    required this.ringkasan,
    required this.isiLengkap,
    required this.imageUrl,
    required this.icon,
  });
}

// 3 BERITA UTAMA UNTUK SLIDER BERANDA
const List<_BeritaKesehatan> _daftarBeritaKesehatan = [
  _BeritaKesehatan(
    kategori: 'Imunisasi',
    judul: 'Jadwal Posyandu & Imunisasi Rutin Puskesmas Putri Ayu',
    tanggal: '27 Nov 2026',
    ringkasan:
        'Pelayanan imunisasi dasar lengkap bayi & balita dibuka setiap Selasa dan Kamis.',
    isiLengkap:
        'Puskesmas Putri Ayu Kota Jambi melayani Posyandu dan imunisasi rutin bagi bayi serta balita setiap hari Selasa dan Kamis pukul 08.00–11.30 WIB. Harap membawa buku KIA/Posyandu serta kartu identitas atau BPJS saat berkunjung.',
    imageUrl:
        'https://images.unsplash.com/photo-1632053002928-1919605ee6f7?auto=format&fit=crop&w=800&q=80',
    icon: Icons.vaccines_rounded,
  ),
  _BeritaKesehatan(
    kategori: 'Edukasi',
    judul: 'Waspada DBD Saat Musim Hujan: Terapkan 3M Plus',
    tanggal: '24 Nov 2026',
    ringkasan:
        'Cegah penyebaran nyamuk Aedes aegypti dengan menguras, menutup, dan mendaur ulang.',
    isiLengkap:
        'Perubahan cuaca dan curah hujan berpotensi meningkatkan perkembangbiakan nyamuk penular DBD. Pastikan bak mandi, vas bunga, dan penampungan air dikuras secara rutin serta tutup rapat wadah air dan singkirkan genangan di sekitar rumah.',
    imageUrl:
        'https://images.unsplash.com/photo-1584515933487-779824d29309?auto=format&fit=crop&w=800&q=80',
    icon: Icons.health_and_safety_rounded,
  ),
  _BeritaKesehatan(
    kategori: 'Layanan',
    judul: 'Pemeriksaan Tekanan Darah & Gula Darah Rutin',
    tanggal: '20 Nov 2026',
    ringkasan:
        'Pantau kondisi kesehatan sejak dini melalui layanan poli dan skrining Puskesmas.',
    isiLengkap:
        'Masyarakat dapat melakukan pemantauan tekanan darah dan gula darah sewaktu sesuai jadwal pelayanan Puskesmas Putri Ayu. Ambil nomor antrean terlebih dahulu melalui menu Antrean Online agar waktu kunjungan lebih tertib.',
    imageUrl:
        'https://images.unsplash.com/photo-1579684385127-1ef15d508118?auto=format&fit=crop&w=800&q=80',
    icon: Icons.favorite_border_rounded,
  ),
];

// DAFTAR LENGKAP BERITA KESEHATAN (TERMASUK BERITA LAINNYA SAAT KLIK "INFO LAINNYA")
const List<_BeritaKesehatan> _semuaBeritaKesehatan = [
  ..._daftarBeritaKesehatan,
  _BeritaKesehatan(
    kategori: 'Gizi & KIA',
    judul: 'Pemberian Makanan Tambahan (PMT) Pemulihan Balita & Ibu Hamil',
    tanggal: '17 Nov 2026',
    ringkasan:
        'Program peningkatan status gizi ibu hamil KEK dan balita di wilayah kerja Puskesmas.',
    isiLengkap:
        'Puskesmas Putri Ayu Kota Jambi menyalurkan Pemberian Makanan Tambahan (PMT) berbasis pangan lokal bagi balita gizi kurang serta ibu hamil Kekurangan Energi Kronis (KEK). Konsultasi gizi tersedia di Poli Gizi setiap hari Senin hingga Jumat pukul 08.00–12.00 WIB.',
    imageUrl:
        'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=800&q=80',
    icon: Icons.restaurant_rounded,
  ),
  _BeritaKesehatan(
    kategori: 'Kesehatan Gigi',
    judul: 'Pemeriksaan Gigi & Mulut Gratis untuk Anak Sekolah Dasar',
    tanggal: '12 Nov 2026',
    ringkasan:
        'Deteksi dini karies gigi dan edukasi cara menyikat gigi yang benar bersama dokter gigi.',
    isiLengkap:
        'Dalam rangka menjaga kesehatan gigi anak sejak usia dini, Poli Gigi Puskesmas Putri Ayu mengadakan pemeriksaan gigi rutin serta edukasi teknik menyikat gigi yang tepat. Orang tua dapat mendampingi anak dengan mengambil nomor antrean Poli Gigi melalui aplikasi JASTY.',
    imageUrl:
        'https://images.unsplash.com/photo-1606811841689-23dfddce3e95?auto=format&fit=crop&w=800&q=80',
    icon: Icons.medical_information_outlined,
  ),
  _BeritaKesehatan(
    kategori: 'Lansia',
    judul: 'Senam Sehat Prolanis & Posbindu PTM Setiap Jumat Pagi',
    tanggal: '08 Nov 2026',
    ringkasan:
        'Ajak keluarga mengikuti senam kebugaran dan pemantauan faktor risiko penyakit tidak menular.',
    isiLengkap:
        'Kegiatan senam bersama peserta Prolanis dan skrining Posbindu PTM dilaksanakan setiap hari Jumat pukul 07.30 WIB di halaman Puskesmas Putri Ayu. Peserta juga mendapatkan pemeriksaan tekanan darah, lingkar perut, dan penyuluhan kesehatan.',
    imageUrl:
        'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=800&q=80',
    icon: Icons.directions_run_rounded,
  ),
];

void _showBeritaDetailSheet(BuildContext context, _BeritaKesehatan berita) {
  final theme = Theme.of(context);
  final colorScheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  showModalBottomSheet(
    context: context,
    backgroundColor: colorScheme.surfaceContainerLow,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 165,
              width: double.infinity,
              child: Image.network(
                berita.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: colorScheme.primaryContainer.withValues(
                    alpha: isDark ? 0.35 : 0.6,
                  ),
                  child: Icon(
                    berita.icon,
                    color: colorScheme.primary,
                    size: 42,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  berita.kategori,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                berita.tanggal,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            berita.judul,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            berita.isiLengkap,
            style: TextStyle(
              fontSize: 13.5,
              color: colorScheme.onSurface,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Tutup',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final PageController _beritaPageController = PageController(
    viewportFraction: 0.92,
  );
  int _activeBeritaIndex = 0;

  @override
  void dispose() {
    _beritaPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil skema warna aktif dari Theme.of(context) agar seluruh teks,
    // kartu, ikon, dan border otomatis menyesuaikan Bright Mode / Dark Mode.
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<JastyCubit, JastyState>(
      builder: (context, state) {
        final antrean = state.antreanAktif;

        return SafeArea(
          child: RefreshIndicator(
            color: colorScheme.primary,
            onRefresh: () => context.read<JastyCubit>().refreshDashboardData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${state.user?.name ?? 'Budi Santoso'}!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Apa yang bisa kami bantu hari ini?',
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Tombol ThemeToggleButton (Bright/Dark Mode) diletakkan tepat
                    // di sebelah tombol Asisten Chatbot JASTY sesuai permintaan.
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ThemeToggleButton(),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Asisten Chatbot JASTY',
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChatbotScreen(),
                            ),
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.primaryContainer,
                            foregroundColor: colorScheme.onPrimaryContainer,
                          ),
                          icon: const Icon(Icons.support_agent_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // HERO CARD ANTREAN AKTIF (ADA MAUPUN BELUM ADA ANTREAN)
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
                        color: JastyColors.orangePrimary.withValues(
                          alpha: 0.24,
                        ),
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
                        child: antrean != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: const Text(
                                          'ANTREAN AKTIF',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ),
                                      StatusBadge(
                                        status: antrean.statusKehadiran,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No. ${antrean.nomorAntrean}',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${antrean.puskesmas} • Poli ${antrean.poli}',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      'STATUS ANTREAN',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Belum Ada Antrean Aktif',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Ambil nomor antrean langsung dari aplikasi.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => context
                                          .read<JastyCubit>()
                                          .changeNavIndex(1),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: JastyColors.orangeDark,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Ambil Nomor Antrean',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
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

                // LAYANAN UNTUK ANDA (INFORMASI LAYANAN, EDUKASI KESEHATAN, RIWAYAT ANTREAN, RIWAYAT KONSULTASI)
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 12),
                  child: Text(
                    'Layanan Untuk Anda',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                      height: 1.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                Row(
                  children: [
                    Expanded(
                      child: _sideServiceCard(
                        icon: Icons.info_outline_rounded,
                        title: 'Informasi Layanan',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(
                                title: const Text('Informasi Layanan'),
                              ),
                              body: const InfoTab(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _sideServiceCard(
                        icon: Icons.menu_book_rounded,
                        title: 'Edukasi Kesehatan',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _EdukasiKesehatanScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _sideServiceCard(
                        icon: Icons.confirmation_number_outlined,
                        title: 'Riwayat Antrean',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _RiwayatAntreanScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _sideServiceCard(
                        icon: Icons.history_edu_rounded,
                        title: 'Riwayat Konsultasi',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const KonsultasiScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // BERITA KESEHATAN (DENGAN GAMBAR & BISA DI-SLIDE)
                Padding(
                  padding: const EdgeInsets.only(top: 22, bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Berita Kesehatan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurface,
                                height: 1.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Geser untuk melihat kabar terbaru Puskesmas',
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const _SemuaBeritaKesehatanScreen(),
                          ),
                        ),
                        child: Text(
                          'Info Lainnya',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: 236,
                  child: PageView.builder(
                    controller: _beritaPageController,
                    padEnds: false,
                    itemCount: _daftarBeritaKesehatan.length,
                    onPageChanged: (index) =>
                        setState(() => _activeBeritaIndex = index),
                    itemBuilder: (context, index) {
                      final berita = _daftarBeritaKesehatan[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == _daftarBeritaKesehatan.length - 1
                              ? 0
                              : 12,
                        ),
                        child: _slideBeritaCard(context, berita),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_daftarBeritaKesehatan.length, (
                    index,
                  ) {
                    final isActive = index == _activeBeritaIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: isActive ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? colorScheme.primary
                            : colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sideServiceCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: [
            if (!isDark)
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
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(
                  alpha: isDark ? 0.38 : 0.65,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: colorScheme.primary, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: colorScheme.onSurface,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: colorScheme.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _slideBeritaCard(BuildContext context, _BeritaKesehatan berita) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => _showBeritaDetailSheet(context, berita),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 118,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    berita.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: isDark ? 0.35 : 0.6,
                      ),
                      child: Icon(
                        berita.icon,
                        color: colorScheme.primary,
                        size: 38,
                      ),
                    ),
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        berita.kategori,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      berita.tanggal,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      berita.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      berita.ringkasan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HALAMAN SEMUA BERITA KESEHATAN (SAAT TOMBOL "INFO LAINNYA" DIKLIK)
class _SemuaBeritaKesehatanScreen extends StatelessWidget {
  const _SemuaBeritaKesehatanScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Berita Kesehatan Lainnya',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: _semuaBeritaKesehatan.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final berita = _semuaBeritaKesehatan[index];
          return InkWell(
            onTap: () => _showBeritaDetailSheet(context, berita),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 145,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          berita.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: colorScheme.primaryContainer.withValues(
                              alpha: isDark ? 0.35 : 0.6,
                            ),
                            child: Icon(
                              berita.icon,
                              color: colorScheme.primary,
                              size: 42,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surface.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              berita.kategori,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          berita.tanggal,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          berita.judul,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          berita.ringkasan,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// HALAMAN KHUSUS EDUKASI KESEHATAN
class _EdukasiKesehatanScreen extends StatelessWidget {
  const _EdukasiKesehatanScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    const daftarEdukasi = [
      (
        kategori: 'Pencegahan Penyakit',
        judul: 'Terapkan Perilaku Hidup Bersih dan Sehat (PHBS)',
        ringkasan:
            'Cuci tangan pakai sabun dengan air mengalir, konsumsi sayur dan buah setiap hari, serta lakukan aktivitas fisik minimal 30 menit.',
        icon: Icons.clean_hands_rounded,
      ),
      (
        kategori: 'Kesehatan Ibu & Anak',
        judul: 'Pentingnya Pemantauan Tumbuh Kembang Balita di Posyandu',
        ringkasan:
            'Penimbangan berat badan, pengukuran tinggi badan, dan imunisasi rutin membantu mendeteksi gangguan tumbuh kembang sejak dini.',
        icon: Icons.child_care_rounded,
      ),
      (
        kategori: 'Penyakit Tidak Menular',
        judul: 'Cegah Hipertensi & Diabetes dengan Pola Makan Seimbang',
        ringkasan:
            'Batasi asupan gula, garam, dan lemak jenuh (GGL), kelola stres dengan baik, serta periksa tekanan darah secara berkala.',
        icon: Icons.monitor_heart_outlined,
      ),
      (
        kategori: 'Kesehatan Lingkungan',
        judul: 'Pemberantasan Sarang Nyamuk (PSN) 3M Plus',
        ringkasan:
            'Menguras tempat penampungan air, menutup rapat wadah air, dan mendaur ulang barang bekas untuk mencegah demam berdarah.',
        icon: Icons.health_and_safety_outlined,
      ),
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Edukasi Kesehatan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: daftarEdukasi.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = daftarEdukasi[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(
                      alpha: isDark ? 0.35 : 0.65,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    item.icon,
                    color: colorScheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.kategori,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.judul,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onSurface,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.ringkasan,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// HALAMAN KHUSUS RIWAYAT ANTREAN SAJA
class _RiwayatAntreanScreen extends StatelessWidget {
  const _RiwayatAntreanScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Riwayat Antrean',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colorScheme.onSurface,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: BlocBuilder<JastyCubit, JastyState>(
        builder: (context, state) {
          final riwayat = state.riwayatAntrean;

          if (riwayat.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.confirmation_number_outlined,
                        color: colorScheme.onPrimaryContainer,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Belum Ada Riwayat Antrean',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Catatan nomor antrean dan riwayat kunjungan poli Anda akan tampil di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: colorScheme.primary,
            onRefresh: () => context.read<JastyCubit>().refreshDashboardData(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: riwayat.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = riwayat[index];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'No. ${item.nomorAntrean}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                          StatusBadge(status: item.statusKehadiran),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${item.puskesmas} • Poli ${item.poli}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tanggal Kunjungan: ${item.tanggalKunjungan}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
