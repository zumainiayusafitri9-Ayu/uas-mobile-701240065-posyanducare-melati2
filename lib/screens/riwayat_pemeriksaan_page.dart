
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anak.dart';
import '../models/pemeriksaan.dart';
import '../providers/pemeriksaan_provider.dart';
import 'form_pemeriksaan_page.dart';

class RiwayatPemeriksaanPage extends StatefulWidget {
  final Anak anak;

  const RiwayatPemeriksaanPage({
    super.key,
    required this.anak,
  });

  @override
  State<RiwayatPemeriksaanPage> createState() =>
      _RiwayatPemeriksaanPageState();
}

class _RiwayatPemeriksaanPageState
    extends State<RiwayatPemeriksaanPage> {
  final Color pinkUtama = const Color(0xFFD979A2);
  final Color pinkMuda = const Color(0xFFFFF1F6);
  final Color warnaTeks = const Color(0xFF704456);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<PemeriksaanProvider>()
            .ambilPemeriksaan(widget.anak.id!);
      }
    });
  }

  String formatTanggal(String tanggal) {
    final date = DateTime.parse(tanggal);

    return '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';
  }

  Future<void> muatUlang() async {
    await context
        .read<PemeriksaanProvider>()
        .ambilPemeriksaan(widget.anak.id!);
  }

  Future<void> tambahData() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPemeriksaanPage(
          anak: widget.anak,
        ),
      ),
    );

    if (!mounted) return;
    await muatUlang();
  }

  Future<void> editData(Pemeriksaan pemeriksaan) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPemeriksaanPage(
          anak: widget.anak,
          pemeriksaan: pemeriksaan,
        ),
      ),
    );

    if (!mounted) return;
    await muatUlang();
  }

  Future<void> hapusData(Pemeriksaan pemeriksaan) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pemeriksaan'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus riwayat pemeriksaan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await context.read<PemeriksaanProvider>().hapusPemeriksaan(
            pemeriksaan.id!,
            widget.anak.id!,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat pemeriksaan berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus data: $e')),
      );
    }
  }

  Widget kartuUkuran({
    required IconData ikon,
    required String judul,
    required String nilai,
    required String satuan,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: pinkMuda,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(ikon, color: pinkUtama, size: 23),
            const SizedBox(height: 7),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: warnaTeks,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              nilai,
              style: TextStyle(
                color: warnaTeks,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              satuan,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget kartuPemeriksaan(Pemeriksaan pemeriksaan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: pinkUtama.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: pinkUtama.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: pinkMuda,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_month,
                  color: pinkUtama,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanggal Pemeriksaan',
                      style: TextStyle(
                        fontSize: 11,
                        color: warnaTeks.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formatTanggal(
                        pemeriksaan.tanggalPemeriksaan,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: warnaTeks,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: pinkUtama),
                onSelected: (value) {
                  if (value == 'edit') {
                    editData(pemeriksaan);
                  } else if (value == 'hapus') {
                    hapusData(pemeriksaan);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 19),
                        SizedBox(width: 8),
                        Text('Edit Data'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'hapus',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete,
                          color: Colors.red,
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text('Hapus Data'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              kartuUkuran(
                ikon: Icons.monitor_weight_outlined,
                judul: 'Berat Badan',
                nilai: pemeriksaan.beratBadan.toString(),
                satuan: 'kg',
              ),
              const SizedBox(width: 8),
              kartuUkuran(
                ikon: Icons.height,
                judul: 'Tinggi Badan',
                nilai: pemeriksaan.tinggiBadan.toString(),
                satuan: 'cm',
              ),
              const SizedBox(width: 8),
              kartuUkuran(
                ikon: Icons.circle_outlined,
                judul: 'Lingkar Kepala',
                nilai: pemeriksaan.lingkarKepala.toString(),
                satuan: 'cm',
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        title: const Text(
          'Riwayat Pemeriksaan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
            decoration: BoxDecoration(
              color: pinkUtama,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.child_care,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Data Pertumbuhan Anak',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.anak.namaAnak,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Pantau perkembangan secara berkala',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<PemeriksaanProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: pinkUtama,
                    ),
                  );
                }

                if (provider.daftarPemeriksaan.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open_outlined,
                            size: 65,
                            color: pinkUtama.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            'Belum Ada Riwayat Pemeriksaan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: warnaTeks,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Tambahkan pemeriksaan untuk mencatat '
                            'perkembangan anak.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 90),
                  children: [
                    Text(
                      'Daftar Pemeriksaan',
                      style: TextStyle(
                        color: warnaTeks,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...provider.daftarPemeriksaan.map(
                      (pemeriksaan) =>
                          kartuPemeriksaan(pemeriksaan),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahData,
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pemeriksaan'),
      ),
    );
  }
}
