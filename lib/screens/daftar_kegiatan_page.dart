
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kegiatan_posyandu.dart';
import '../providers/kegiatan_provider.dart';
import 'form_kegiatan_page.dart';

class DaftarKegiatanPage extends StatefulWidget {
  const DaftarKegiatanPage({super.key});

  @override
  State<DaftarKegiatanPage> createState() =>
      _DaftarKegiatanPageState();
}

class _DaftarKegiatanPageState
    extends State<DaftarKegiatanPage> {
  final Color pinkUtama = const Color(0xFFD979A2);
  final Color warnaTeks = const Color(0xFF704456);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<KegiatanProvider>().ambilSemuaKegiatan();
    });
  }

  Future<void> bukaForm([KegiatanPosyandu? kegiatan]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormKegiatanPage(
          kegiatan: kegiatan,
        ),
      ),
    );
  }

  // Konfirmasi sebelum menghapus kegiatan
  Future<void> konfirmasiHapus(
    KegiatanPosyandu kegiatan,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Kegiatan'),
          content: Text(
            'Apakah kamu yakin ingin menghapus kegiatan "${kegiatan.judul}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (yakin == true && kegiatan.id != null) {
      try {
        await context
            .read<KegiatanProvider>()
            .hapusKegiatan(kegiatan.id!);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kegiatan berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Kegiatan gagal dihapus. Silakan coba lagi.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Kartu informasi kegiatan
  Widget kartuKegiatan(KegiatanPosyandu kegiatan) {
    final bool selesai = kegiatan.status == 'Selesai';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE5EF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: pinkUtama,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kegiatan.judul,
                      style: TextStyle(
                        color: warnaTeks,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: selesai
                            ? Colors.green.shade50
                            : const Color(0xFFFFE5EF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kegiatan.status,
                        style: TextStyle(
                          color: selesai
                              ? Colors.green.shade700
                              : pinkUtama,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 25),

          infoKegiatan(
            Icons.calendar_today,
            kegiatan.tanggal,
          ),
          const SizedBox(height: 9),

          infoKegiatan(
            Icons.access_time,
            kegiatan.waktu,
          ),
          const SizedBox(height: 9),

          infoKegiatan(
            Icons.location_on_outlined,
            kegiatan.lokasi,
          ),

          const SizedBox(height: 13),

          Text(
            'Keterangan',
            style: TextStyle(
              color: warnaTeks,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 5),

          Text(
            kegiatan.keterangan,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => bukaForm(kegiatan),
                icon: const Icon(Icons.edit, size: 17),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: pinkUtama,
                ),
              ),
              const SizedBox(width: 5),

              TextButton.icon(
                onPressed: () => konfirmasiHapus(kegiatan),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 17,
                ),
                label: const Text('Hapus'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Informasi tanggal, waktu, dan lokasi
  Widget infoKegiatan(IconData icon, String isi) {
    return Row(
      children: [
        Icon(
          icon,
          color: pinkUtama,
          size: 18,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            isi,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      body: Consumer<KegiatanProvider>(
        builder: (context, provider, child) {
          // Tampilan loading
          if (provider.sedangMemuat) {
            return Center(
              child: CircularProgressIndicator(
                color: pinkUtama,
              ),
            );
          }

          // Tampilan jika terjadi error
          if (provider.pesanError != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 65,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      provider.pesanError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: warnaTeks,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: provider.ambilSemuaKegiatan,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pinkUtama,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Tampilan jika belum ada kegiatan
          if (provider.daftarKegiatan.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_note_rounded,
                      size: 75,
                      color: pinkUtama,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'Belum Ada Kegiatan',
                      style: TextStyle(
                        color: warnaTeks,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Silakan tambahkan informasi kegiatan Posyandu Melati 2.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Tampilan daftar kegiatan
          return RefreshIndicator(
            color: pinkUtama,
            onRefresh: provider.ambilSemuaKegiatan,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Informasi dan Jadwal Kegiatan',
                  style: TextStyle(
                    color: warnaTeks,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Daftar kegiatan Posyandu Melati 2.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),

                ...provider.daftarKegiatan.map(
                  (kegiatan) => kartuKegiatan(kegiatan),
                ),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bukaForm(),
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kegiatan'),
      ),
    );
  }
}
