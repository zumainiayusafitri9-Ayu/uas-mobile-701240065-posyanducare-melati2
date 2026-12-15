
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

    await context
        .read<PemeriksaanProvider>()
        .ambilPemeriksaan(widget.anak.id!);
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

    await context
        .read<PemeriksaanProvider>()
        .ambilPemeriksaan(widget.anak.id!);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemeriksaan'),
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.pink.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nama Anak',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.anak.namaAnak,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Consumer<PemeriksaanProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (provider.daftarPemeriksaan.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada riwayat pemeriksaan.',
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.daftarPemeriksaan.length,
                  itemBuilder: (context, index) {
                    final pemeriksaan =
                        provider.daftarPemeriksaan[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  color: Colors.pink.shade300,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    formatTanggal(
                                      pemeriksaan.tanggalPemeriksaan,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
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
                                          Icon(Icons.edit),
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
                            const Divider(height: 24),
                            Text(
                              'Berat Badan: '
                              '${pemeriksaan.beratBadan} kg',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tinggi Badan: '
                              '${pemeriksaan.tinggiBadan} cm',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Lingkar Kepala: '
                              '${pemeriksaan.lingkarKepala} cm',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahData,
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pemeriksaan'),
      ),
    );
  }
}
