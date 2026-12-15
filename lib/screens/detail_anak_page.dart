
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/anak.dart';
import '../models/pemeriksaan.dart';
import '../providers/pemeriksaan_provider.dart';
import '../data/who_weight_for_age_data.dart';
import 'riwayat_pemeriksaan_page.dart';

class DetailAnakPage extends StatefulWidget {
  final Anak anak;

  const DetailAnakPage({
    super.key,
    required this.anak,
  });

  @override
  State<DetailAnakPage> createState() => _DetailAnakPageState();
}

class _DetailAnakPageState extends State<DetailAnakPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context
          .read<PemeriksaanProvider>()
          .ambilPemeriksaan(widget.anak.id!);
    });
  }

  Widget buatDetail(String label, String nilai, IconData icon) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.pink.shade400,
          size: 28,
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          nilai,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  double hitungUmurBulan(String tanggalLahir, String tanggalPeriksa) {
    try {
      final lahir = DateTime.parse(tanggalLahir);
      final periksa = DateTime.parse(tanggalPeriksa);

      if (periksa.isBefore(lahir)) return -1;

      return periksa.difference(lahir).inDays / 30.4375;
    } catch (_) {
      return -1;
    }
  }

  Widget buatGrafikBBU(List<Pemeriksaan> data) {
    final referensi = WhoWeightForAgeData
        .berdasarkanJenisKelamin(widget.anak.jenisKelamin);

    final dataUrut = [...data]
      ..sort((a, b) =>
          a.tanggalPemeriksaan.compareTo(b.tanggalPemeriksaan));

    final dataValid = dataUrut.where((item) {
      final umur = hitungUmurBulan(
        widget.anak.tanggalLahir,
        item.tanggalPemeriksaan,
      );

      return item.beratBadan > 0 && umur >= 0 && umur <= 60;
    }).toList();

    final warnaKurva = [
      Colors.red.shade400,
      Colors.orange.shade400,
      Colors.green.shade400,
      Colors.blue.shade500,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.red.shade400,
    ];

    final namaKurva = [
      '-3 SD',
      '-2 SD',
      '-1 SD',
      'Median',
      '+1 SD',
      '+2 SD',
      '+3 SD',
    ];

    double nilaiKurva(WhoWeightForAgePoint p, int index) {
      switch (index) {
        case 0:
          return p.sd3Negatif;
        case 1:
          return p.sd2Negatif;
        case 2:
          return p.sd1Negatif;
        case 3:
          return p.sd0;
        case 4:
          return p.sd1;
        case 5:
          return p.sd2;
        default:
          return p.sd3;
      }
    }

    final garisReferensi = List.generate(7, (index) {
      return LineChartBarData(
        spots: referensi.map((p) {
          return FlSpot(
            p.umurBulan.toDouble(),
            nilaiKurva(p, index),
          );
        }).toList(),
        isCurved: true,
        color: warnaKurva[index],
        barWidth: index == 3 ? 2.5 : 1.5,
        dotData: const FlDotData(show: false),
        belowBarData: BarAreaData(show: false),
      );
    });

    final titikAnak = dataValid.map((item) {
      return FlSpot(
        hitungUmurBulan(
          widget.anak.tanggalLahir,
          item.tanggalPemeriksaan,
        ),
        item.beratBadan,
      );
    }).toList();

    final semuaGaris = [
      ...garisReferensi,
      LineChartBarData(
        spots: titikAnak,
        isCurved: false,
        color: Colors.pink.shade700,
        barWidth: 3,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, bar, index) {
            return FlDotCirclePainter(
              radius: 5,
              color: Colors.pink.shade700,
              strokeWidth: 2,
              strokeColor: Colors.white,
            );
          },
        ),
        belowBarData: BarAreaData(show: false),
      ),
    ];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Grafik Berat Badan Menurut Umur (BB/U)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Jenis kelamin: ${widget.anak.jenisKelamin}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Standar pertumbuhan WHO usia 0–60 bulan',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 280,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: 60,
                  minY: 0,
                  maxY: 30,
                  clipData: const FlClipData.all(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,
                    horizontalInterval: 5,
                    verticalInterval: 5,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.shade300,
                        strokeWidth: 0.7,
                      );
                    },
                    getDrawingVerticalLine: (value) {
                      return FlLine(
                        color: Colors.grey.shade200,
                        strokeWidth: 0.5,
                      );
                    },
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(
                      color: Colors.grey.shade400,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text(
                        'Berat badan (kg)',
                        style: TextStyle(fontSize: 10),
                      ),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        interval: 5,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text(
                        'Umur (bulan)',
                        style: TextStyle(fontSize: 10),
                      ),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 10,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(fontSize: 9),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: semuaGaris,
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Keterangan kurva:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: List.generate(7, (index) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 18,
                      height: 3,
                      color: warnaKurva[index],
                    ),
                    const SizedBox(width: 5),
                    Text(
                      namaKurva[index],
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                );
              }),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.pink.shade700,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Hasil pemeriksaan anak',
                  style: TextStyle(fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (dataValid.isEmpty)
              const Text(
                'Belum ada data pemeriksaan pada rentang usia 0–60 bulan.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              )
            else
              Text(
                'Pemeriksaan terakhir: '
                '${dataValid.last.beratBadan.toStringAsFixed(1)} kg',
                style: TextStyle(
                  color: Colors.pink.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 8),
            const Text(
              'Catatan: Grafik ini merupakan alat bantu pemantauan '
              'BB/U, bukan diagnosis kesehatan.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buatGrafikTinggi(List<Pemeriksaan> data) {
    final dataUrut = [...data]
      ..sort((a, b) =>
          a.tanggalPemeriksaan.compareTo(b.tanggalPemeriksaan));

    final dataValid = dataUrut
        .where((item) => item.tinggiBadan > 0)
        .toList();

    if (dataValid.isEmpty) {
      return Card(
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 16),
        child: const Padding(
          padding: EdgeInsets.all(18),
          child: Text('Belum ada data pemeriksaan tinggi badan.'),
        ),
      );
    }

    final nilai = dataValid.map((e) => e.tinggiBadan).toList();
    final minimum = nilai.reduce((a, b) => a < b ? a : b);
    final maksimum = nilai.reduce((a, b) => a > b ? a : b);
    final jarak = maksimum == minimum ? 1.0 : (maksimum - minimum) * 0.2;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perkembangan Tinggi Badan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Satuan: cm',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 190,
              child: LineChart(
                LineChartData(
                  minY: (minimum - jarak) < 0 ? 0 : minimum - jarak,
                  maxY: maksimum + jarak,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();

                          if (index < 0 || index >= dataValid.length) {
                            return const SizedBox.shrink();
                          }

                          final tanggal =
                              dataValid[index].tanggalPemeriksaan;

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              tanggal.length >= 10
                                  ? tanggal.substring(5, 10)
                                  : tanggal,
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        dataValid.length,
                        (index) => FlSpot(
                          index.toDouble(),
                          dataValid[index].tinggiBadan,
                        ),
                      ),
                      isCurved: true,
                      color: Colors.purple.shade300,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.purple.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Pemeriksaan terakhir: '
              '${nilai.last.toStringAsFixed(1)} cm',
              style: TextStyle(
                color: Colors.purple.shade400,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        title: const Text('Detail Data Anak'),
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
      ),
      body: Consumer<PemeriksaanProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.pink.shade100,
                  child: const Icon(
                    Icons.child_care,
                    color: Colors.pink,
                    size: 55,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  widget.anak.namaAnak,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Identitas Anak',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              buatDetail(
                'Nama Lengkap Anak',
                widget.anak.namaAnak,
                Icons.child_care,
              ),
              buatDetail(
                'Tanggal Lahir',
                widget.anak.tanggalLahir,
                Icons.calendar_today,
              ),
              buatDetail(
                'Jenis Kelamin',
                widget.anak.jenisKelamin,
                Icons.person,
              ),
              const SizedBox(height: 12),
              const Text(
                'Data Orang Tua',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              buatDetail(
                'Nama Ayah',
                widget.anak.namaAyah,
                Icons.person_outline,
              ),
              buatDetail(
                'Nama Ibu',
                widget.anak.namaIbu,
                Icons.person_outline,
              ),
              buatDetail(
                'Alamat',
                widget.anak.alamat,
                Icons.home_outlined,
              ),
              const SizedBox(height: 20),
              const Text(
                'Grafik Pertumbuhan Anak',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (provider.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(
                      color: Colors.pink,
                    ),
                  ),
                )
              else ...[
                buatGrafikBBU(provider.daftarPemeriksaan),
                buatGrafikTinggi(provider.daftarPemeriksaan),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final pemeriksaanProvider =
                        context.read<PemeriksaanProvider>();

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RiwayatPemeriksaanPage(
                          anak: widget.anak,
                        ),
                      ),
                    );

                    if (!mounted) return;

                    await pemeriksaanProvider.ambilPemeriksaan(
                      widget.anak.id!,
                    );
                  },
                  icon: const Icon(Icons.monitor_heart),
                  label: const Text(
                    'Riwayat Pemeriksaan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade300,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
