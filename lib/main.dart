
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import 'providers/anak_provider.dart';
import 'providers/pemeriksaan_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/kegiatan_provider.dart';
import 'providers/kader_provider.dart';

import 'screens/daftar_anak_page.dart';
import 'screens/login_page.dart';
import 'screens/daftar_kegiatan_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AnakProvider()),
        ChangeNotifierProvider(create: (_) => PemeriksaanProvider()),
        ChangeNotifierProvider(create: (_) => KegiatanProvider()),
        ChangeNotifierProvider(create: (_) => KaderProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..cekStatusLogin(),
        ),
      ],
      child: const PosyanduCareApp(),
    ),
  );
}

class PosyanduCareApp extends StatelessWidget {
  const PosyanduCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PosyanduCare Melati 2',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFFFF5F8),
        useMaterial3: true,
      ),
            home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Colors.pink,
                ),
              ),
            );
          }

          return auth.isLogin
              ? const DashboardPage()
              : const LoginPage();
        },
      ),
    );
  }
}
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int halamanAktif = 0;

  final Color pinkUtama = const Color(0xFFD979A2);
  final Color pinkMuda = const Color(0xFFFFE5EF);
  final Color warnaTeks = const Color(0xFF704456);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<AnakProvider>().ambilSemuaAnak();
      context.read<KaderProvider>().ambilDataKader();
    });
  }

  void bukaDataAnak() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DaftarAnakPage(),
      ),
    ).then((_) {
      if (!mounted) return;
      context.read<AnakProvider>().ambilSemuaAnak();
    });
  }

  Future<void> keluar() async {
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> judulHalaman = [
      'PosyanduCare Melati 2',
      'Pelayanan Posyandu',
      'Kegiatan Posyandu',
      'Artikel Ibu dan Anak',
      'Akun Kader',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          judulHalaman[halamanAktif],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            onPressed: keluar,
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: IndexedStack(
        index: halamanAktif,
        children: [
          halamanBeranda(),
          halamanPelayanan(),
          halamanKegiatan(),
          halamanArtikel(),
          halamanAkun(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: halamanAktif,
        onTap: (index) {
          setState(() {
            halamanAktif = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: pinkUtama,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_rounded),
            label: 'Pelayanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Kegiatan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Artikel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Akun',
          ),
        ],
      ),
    );
  }

  Widget halamanBeranda() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE9A5C1),
                  Color(0xFFD979A2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat Datang!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'PosyanduCare Melati 2',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Melayani dengan sepenuh hati '
                        'untuk ibu dan anak.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.child_friendly_rounded,
                  color: Colors.white,
                  size: 75,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Menu Utama',
            style: TextStyle(
              color: warnaTeks,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          menuUtama(
            icon: Icons.favorite_rounded,
            judul: 'Layanan Posyandu',
            deskripsi: 'Pendataan bayi dan balita',
            warna: const Color(0xFFD979A2),
            aksi: bukaDataAnak,
          ),
          const SizedBox(height: 12),
          menuUtama(
            icon: Icons.calendar_month_rounded,
            judul: 'Kegiatan Posyandu',
            deskripsi: 'Informasi kegiatan Posyandu',
            warna: const Color(0xFFE5A2BD),
            aksi: () {
              setState(() {
                halamanAktif = 2;
              });
            },
          ),
          const SizedBox(height: 12),
          menuUtama(
            icon: Icons.menu_book_rounded,
            judul: 'Artikel Ibu dan Anak',
            deskripsi: 'Informasi kesehatan ibu dan anak',
            warna: const Color(0xFFC982A1),
            aksi: () {
              setState(() {
                halamanAktif = 3;
              });
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Statistik Posyandu',
            style: TextStyle(
              color: warnaTeks,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          grafikJumlahAnak(),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profil Posyandu',
                  style: TextStyle(
                    color: warnaTeks,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                profilBaris('Nama', 'Posyandu Melati 2'),
                profilBaris('Desa', 'Simpang Sungai Duren'),
                profilBaris('Layanan', 'Ibu dan Anak'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'PosyanduCare Melati 2',
              style: TextStyle(
                color: pinkUtama,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget grafikJumlahAnak() {
    return Consumer<AnakProvider>(
      builder: (context, provider, child) {
        final daftarAnak = provider.daftarAnak;
        final totalAnak = daftarAnak.length;

        final jumlahLakiLaki = daftarAnak.where((anak) {
          final jenis = anak.jenisKelamin.toLowerCase().trim();
          return jenis.contains('laki');
        }).length;

        final jumlahPerempuan = daftarAnak.where((anak) {
          final jenis = anak.jenisKelamin.toLowerCase().trim();
          return jenis.contains('perempuan');
        }).length;

        if (provider.isLoading) {
          return const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: CircularProgressIndicator(
                  color: Colors.pink,
                ),
              ),
            ),
          );
        }

        return Card(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jumlah Bayi dan Balita Terdaftar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF704456),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Data berdasarkan jenis kelamin',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE5EF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Total Anak Terdaftar',
                        style: TextStyle(
                          color: Color(0xFF704456),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$totalAnak',
                        style: const TextStyle(
                          color: Color(0xFFD979A2),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Anak',
                        style: TextStyle(
                          color: Color(0xFF704456),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (totalAnak == 0)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Belum ada data anak yang terdaftar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 180,
                    child: PieChart(
                      PieChartData(
                        centerSpaceRadius: 38,
                        sectionsSpace: 4,
                        sections: [
                          if (jumlahLakiLaki > 0)
                            PieChartSectionData(
                              value: jumlahLakiLaki.toDouble(),
                              color: const Color(0xFFD979A2),
                              title: '$jumlahLakiLaki',
                              radius: 55,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          if (jumlahPerempuan > 0)
                            PieChartSectionData(
                              value: jumlahPerempuan.toDouble(),
                              color: const Color(0xFFE8B4CB),
                              title: '$jumlahPerempuan',
                              radius: 55,
                              titleStyle: const TextStyle(
                                color: Color(0xFF704456),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      indikatorGrafik(
                        const Color(0xFFD979A2),
                        'Laki-laki',
                        jumlahLakiLaki,
                      ),
                      const SizedBox(width: 24),
                      indikatorGrafik(
                        const Color(0xFFE8B4CB),
                        'Perempuan',
                        jumlahPerempuan,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget indikatorGrafik(Color warna, String judul, int jumlah) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: warna,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$judul ($jumlah)',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget menuUtama({
    required IconData icon,
    required String judul,
    required String deskripsi,
    required Color warna,
    required VoidCallback aksi,
  }) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withValues(alpha: 0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: warna, size: 30),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      color: warnaTeks,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    deskripsi,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: warna,
            ),
          ],
        ),
      ),
    );
  }

  Widget profilBaris(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 75,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              isi,
              style: TextStyle(
                color: warnaTeks,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget halamanPelayanan() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Layanan Posyandu',
            style: TextStyle(
              color: warnaTeks,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih layanan yang ingin digunakan.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 18),
          menuUtama(
            icon: Icons.child_care_rounded,
            judul: 'Data Bayi dan Balita',
            deskripsi: 'Tambah, lihat, ubah, dan hapus data anak',
            warna: const Color(0xFFD979A2),
            aksi: bukaDataAnak,
          ),
          const SizedBox(height: 12),
          menuUtama(
            icon: Icons.monitor_weight_rounded,
            judul: 'Pemeriksaan dan Riwayat',
            deskripsi: 'Catatan pemeriksaan setiap anak',
            warna: const Color(0xFFE5A2BD),
            aksi: bukaDataAnak,
          ),
        ],
      ),
    );
  }

  Widget halamanKegiatan() {
    return const DaftarKegiatanPage();
  }

  
  // DAFTAR ARTIKEL IBU DAN ANAK
  Widget halamanArtikel() {
    final List<Map<String, dynamic>> daftarArtikel = [
      {
        'judul': 'Pentingnya Imunisasi untuk Anak',
        'kategori': 'Kesehatan Anak',
        'deskripsi':
            'Mengenal manfaat imunisasi untuk membantu melindungi anak dari berbagai penyakit.',
        'isi':
            'Imunisasi merupakan salah satu upaya penting untuk melindungi anak dari penyakit yang dapat dicegah dengan vaksin. Orang tua perlu memperhatikan jadwal imunisasi sesuai anjuran tenaga kesehatan. Kader Posyandu dapat membantu mengingatkan jadwal imunisasi anak.',
        'icon': Icons.vaccines_rounded,
      },
      {
        'judul': 'Memantau Pertumbuhan Balita',
        'kategori': 'Tumbuh Kembang',
        'deskripsi':
            'Pentingnya melakukan penimbangan dan pengukuran tinggi badan secara rutin.',
        'isi':
            'Pemantauan pertumbuhan balita dilakukan secara rutin melalui penimbangan berat badan dan pengukuran tinggi badan. Hasil pengukuran dicatat untuk melihat perkembangan anak dari waktu ke waktu. Jika terdapat hasil yang perlu diperhatikan, orang tua dapat berkonsultasi dengan tenaga kesehatan.',
        'icon': Icons.monitor_weight_rounded,
      },
      {
        'judul': 'Makanan Bergizi untuk Anak',
        'kategori': 'Gizi Anak',
        'deskripsi':
            'Mengenal makanan bergizi untuk mendukung pertumbuhan dan perkembangan anak.',
        'isi':
            'Anak membutuhkan makanan yang beragam dan bergizi untuk mendukung pertumbuhannya. Berikan makanan yang mengandung sumber karbohidrat, protein, sayuran, dan buah. Sesuaikan tekstur serta jenis makanan dengan usia dan kemampuan anak.',
        'icon': Icons.restaurant_rounded,
      },
      {
        'judul': 'Menjaga Kesehatan Ibu Hamil',
        'kategori': 'Kesehatan Ibu',
        'deskripsi':
            'Pentingnya pemeriksaan kehamilan dan menjaga kesehatan selama masa kehamilan.',
        'isi':
            'Ibu hamil dianjurkan melakukan pemeriksaan kehamilan secara rutin sesuai jadwal tenaga kesehatan. Pemeriksaan membantu memantau kondisi ibu dan perkembangan janin. Ibu juga perlu menjaga pola makan, istirahat yang cukup, dan mengikuti anjuran tenaga kesehatan.',
        'icon': Icons.pregnant_woman_rounded,
      },
      {
        'judul': 'Pentingnya Kebersihan Lingkungan',
        'kategori': 'Pola Hidup Sehat',
        'deskripsi':
            'Menjaga kebersihan rumah dan lingkungan untuk mendukung kesehatan keluarga.',
        'isi':
            'Lingkungan yang bersih membantu keluarga terhindar dari berbagai sumber penyakit. Biasakan membuang sampah pada tempatnya, membersihkan tempat penampungan air, menjaga kebersihan makanan, dan membiasakan mencuci tangan dengan sabun.',
        'icon': Icons.clean_hands_rounded,
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // HEADER ARTIKEL
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE9A5C1),
                Color(0xFFD979A2),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: pinkUtama.withValues(alpha: 0.18),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pusat Informasi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Artikel Ibu dan Anak',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Informasi dan edukasi kesehatan untuk mendukung keluarga sehat.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${daftarArtikel.length} Artikel Tersedia',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 55,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // JUDUL DAFTAR
        Row(
          children: [
            Container(
              width: 5,
              height: 23,
              decoration: BoxDecoration(
                color: pinkUtama,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Artikel untuk Keluarga',
                style: TextStyle(
                  color: warnaTeks,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        const Text(
          'Pilih artikel untuk membaca informasi selengkapnya.',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 15),

        // KARTU ARTIKEL
        ...daftarArtikel.map((artikel) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color: pinkMuda,
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => tampilkanDetailArtikel(artikel),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        color: pinkMuda,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        artikel['icon'] as IconData,
                        color: pinkUtama,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: pinkMuda,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              artikel['kategori'] as String,
                              style: TextStyle(
                                color: pinkUtama,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            artikel['judul'] as String,
                            style: TextStyle(
                              color: warnaTeks,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            artikel['deskripsi'] as String,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'Baca Selengkapnya',
                                style: TextStyle(
                                  color: pinkUtama,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: pinkUtama,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  // DETAIL ARTIKEL
  void tampilkanDetailArtikel(Map<String, dynamic> artikel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (detailContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(detailContext).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFFFF5F8),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: pinkMuda,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(
                        artikel['icon'] as IconData,
                        color: pinkUtama,
                        size: 42,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: pinkMuda,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        artikel['kategori'] as String,
                        style: TextStyle(
                          color: pinkUtama,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  Text(
                    artikel['judul'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: warnaTeks,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      artikel['isi'] as String,
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        color: warnaTeks,
                        fontSize: 14,
                        height: 1.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(detailContext);
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Tutup Artikel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pinkUtama,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Widget halamanDalamPengembangan({
    required IconData icon,
    required String judul,
    required String deskripsi,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 75, color: pinkUtama),
            const SizedBox(height: 18),
            Text(
              judul,
              style: TextStyle(
                color: warnaTeks,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              deskripsi,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  
// DIALOG TAMBAH DAN EDIT KADER
Widget halamanAkun() {
  return Consumer<KaderProvider>(
    builder: (context, provider, child) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER PROFIL POSYANDU
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    pinkUtama,
                    pinkUtama.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 43,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.groups_rounded,
                      size: 48,
                      color: pinkUtama,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Data Kader Posyandu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Posyandu Melati 2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${provider.daftarKader.length} Kader Terdaftar',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // JUDUL DAN TOMBOL TAMBAH
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Daftar Nama Kader',
                    style: TextStyle(
                      color: warnaTeks,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: provider.sedangMemuat ||
                          provider.pesanError != null
                      ? null
                      : () => dialogKader(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pinkUtama,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // LOADING
            if (provider.sedangMemuat)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(
                    color: Colors.pink,
                  ),
                ),
              )

            // PESAN ERROR DAN COBA LAGI
            else if (provider.pesanError != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 45,
                      color: pinkUtama,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.pesanError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        provider.ambilDataKader();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pinkUtama,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )

            // DATA KOSONG
            else if (provider.daftarKader.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 45,
                      color: pinkUtama,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada data kader.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )

            // DAFTAR KADER
            else
              ...provider.daftarKader.map((kader) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: pinkUtama.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 7,
                    ),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: pinkMuda,
                      child: Icon(
                        Icons.person_rounded,
                        color: pinkUtama,
                        size: 27,
                      ),
                    ),
                    title: Text(
                      kader.namaKader,
                      style: TextStyle(
                        color: warnaTeks,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: const Text(
                      'Kader Posyandu Melati 2',
                      style: TextStyle(fontSize: 12),
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: pinkUtama,
                      ),
                      onSelected: (pilihan) {
                        if (pilihan == 'edit') {
                          dialogKader(
                            id: kader.id,
                            nama: kader.namaKader,
                          );
                        } else if (pilihan == 'hapus') {
                          konfirmasiHapusKader(
                            kader.id!,
                            kader.namaKader,
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, size: 18),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'hapus',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text('Hapus'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 20),

            // TOMBOL LOGOUT
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: keluar,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari Aplikasi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pinkUtama,
                  side: BorderSide(color: pinkUtama),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      );
    },
  );
}
// KONFIRMASI HAPUS KADER

// DIALOG TAMBAH DAN EDIT KADER
Future<void> dialogKader({
  int? id,
  String? nama,
}) async {
  final controller = TextEditingController(text: nama ?? '');
  final messenger = ScaffoldMessenger.of(context);
  final provider = context.read<KaderProvider>();

  bool sedangMenyimpan = false;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (_, setDialogState) {
          return AlertDialog(
            title: Text(
              id == null ? 'Tambah Kader' : 'Edit Kader',
            ),
            content: TextField(
              controller: controller,
              enabled: !sedangMenyimpan,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Kader',
                hintText: 'Masukkan nama kader',
                border: OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: sedangMenyimpan
                    ? null
                    : () {
                        Navigator.pop(dialogContext);
                      },
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: sedangMenyimpan
                    ? null
                    : () async {
                        final namaBaru = controller.text.trim();

                        if (namaBaru.isEmpty) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Nama kader tidak boleh kosong.',
                              ),
                            ),
                          );
                          return;
                        }

                        if (namaBaru.length < 2) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Nama kader minimal 2 karakter.',
                              ),
                            ),
                          );
                          return;
                        }

                        setDialogState(() {
                          sedangMenyimpan = true;
                        });

                        try {
                          if (id == null) {
                            await provider.tambahKader(namaBaru);
                          } else {
                            await provider.editKader(
                              id,
                              namaBaru,
                            );
                          }

                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }

                          Navigator.pop(dialogContext);

                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                id == null
                                    ? 'Kader berhasil ditambahkan.'
                                    : 'Nama kader berhasil diperbarui.',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() {
                            sedangMenyimpan = false;
                          });

                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Nama kader sudah terdaftar atau terjadi kesalahan.',
                              ),
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: pinkUtama,
                  foregroundColor: Colors.white,
                ),
                child: sedangMenyimpan
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
}

// KONFIRMASI HAPUS KADER
Future<void> konfirmasiHapusKader(
  int id,
  String nama,
) async {
  final konfirmasi = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Hapus Kader'),
        content: Text(
          'Apakah kamu yakin ingin menghapus kader $nama?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  if (konfirmasi != true || !mounted) return;

  try {
    await context.read<KaderProvider>().hapusKader(id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data kader berhasil dihapus.'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal menghapus kader: $e'),
      ),
    );
  }
}

// PENUTUP CLASS _DashboardPageState
}
