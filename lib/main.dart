
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import 'providers/anak_provider.dart';
import 'providers/pemeriksaan_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/kegiatan_provider.dart';

import 'screens/daftar_anak_page.dart';
import 'screens/login_page.dart';
import 'screens/daftar_kegiatan_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AnakProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => PemeriksaanProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => KegiatanProvider(),
        ),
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
          // Banner sambutan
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

          // Grafik jumlah bayi dan balita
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

          // Profil Posyandu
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
                profilBaris(
                  'Desa',
                  'Simpang Sungai Duren',
                ),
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

  // Grafik jumlah anak berdasarkan jenis kelamin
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
                        style: TextStyle(
                          color: Colors.grey,
                        ),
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

  Widget indikatorGrafik(
    Color warna,
    String judul,
    int jumlah,
  ) {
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
              child: Icon(
                icon,
                color: warna,
                size: 30,
              ),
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

  Widget halamanArtikel() {
    return halamanDalamPengembangan(
      icon: Icons.menu_book_rounded,
      judul: 'Artikel Ibu dan Anak',
      deskripsi:
          'Halaman ini disiapkan untuk menampilkan '
          'informasi kesehatan ibu dan anak.',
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
            Icon(
              icon,
              size: 75,
              color: pinkUtama,
            ),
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

  Widget halamanAkun() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 45,
              backgroundColor: pinkMuda,
              child: Icon(
                Icons.person_rounded,
                size: 50,
                color: pinkUtama,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Akun Kader Posyandu',
              style: TextStyle(
                color: warnaTeks,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Posyandu Melati 2',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: keluar,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari Aplikasi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pinkUtama,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
