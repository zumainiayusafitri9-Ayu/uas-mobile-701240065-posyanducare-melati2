
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anak.dart';
import '../providers/anak_provider.dart';
import 'form_anak_page.dart';
import 'detail_anak_page.dart';

class DaftarAnakPage extends StatefulWidget {
  const DaftarAnakPage({super.key});

  @override
  State<DaftarAnakPage> createState() => _DaftarAnakPageState();
}

class _DaftarAnakPageState extends State<DaftarAnakPage> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnakProvider>().ambilSemuaAnak();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void bukaDetail(Anak anak) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailAnakPage(anak: anak),
      ),
    );
  }

  void bukaEdit(Anak anak) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FormAnakPage(anak: anak),
      ),
    );
  }

  Future<void> konfirmasiHapus(Anak anak) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text(
          'Apakah data ${anak.namaAnak} ingin dihapus?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju == true && anak.id != null && mounted) {
      await context.read<AnakProvider>().hapusAnak(anak.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),

      appBar: AppBar(
        title: const Text('Data Bayi dan Balita'),
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const FormAnakPage(),
            ),
          );
        },
      ),

      body: Consumer<AnakProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.daftarAnak.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.child_care,
                    size: 70,
                    color: Colors.pink,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada data bayi dan balita.',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 6),
                  Text('Silakan tambahkan data baru.'),
                ],
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    provider.cariAnak(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari nama bayi atau balita...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.pink,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              provider.cariAnak('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: provider.hasilPencarian.isEmpty
                    ? const Center(
                        child: Text(
                          'Data anak tidak ditemukan.',
                          style: TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: provider.hasilPencarian.length,
                        itemBuilder: (context, index) {
                          final anak =
                              provider.hasilPencarian[index];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () => bukaDetail(anak),

                              leading: CircleAvatar(
                                backgroundColor:
                                    Colors.pink.shade100,
                                child: const Icon(
                                  Icons.child_care,
                                  color: Colors.pink,
                                ),
                              ),

                              title: Text(
                                anak.namaAnak,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              subtitle: Text(
                                'Tanggal lahir: ${anak.tanggalLahir}\n'
                                'Jenis kelamin: ${anak.jenisKelamin}',
                              ),

                              trailing: PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert),
                                onSelected: (value) {
                                  if (value == 'detail') {
                                    bukaDetail(anak);
                                  } else if (value == 'edit') {
                                    bukaEdit(anak);
                                  } else if (value == 'hapus') {
                                    konfirmasiHapus(anak);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'detail',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.visibility,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Lihat Detail'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit,
                                          color: Colors.orange,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Edit Data'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'hapus',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        SizedBox(width: 10),
                                        Text('Hapus Data'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
