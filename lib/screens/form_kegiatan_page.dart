import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kegiatan_posyandu.dart';
import '../providers/kegiatan_provider.dart';

class FormKegiatanPage extends StatefulWidget {
  final KegiatanPosyandu? kegiatan;

  const FormKegiatanPage({
    super.key,
    this.kegiatan,
  });

  @override
  State<FormKegiatanPage> createState() => _FormKegiatanPageState();
}

class _FormKegiatanPageState extends State<FormKegiatanPage> {
  final _formKey = GlobalKey<FormState>();

  final judulController = TextEditingController();
  final tanggalController = TextEditingController();
  final waktuController = TextEditingController();
  final lokasiController = TextEditingController();
  final keteranganController = TextEditingController();

  String status = 'Terjadwal';

  final Color pinkUtama = const Color(0xFFD979A2);
  final Color warnaTeks = const Color(0xFF704456);

  @override
  void initState() {
    super.initState();

    final kegiatan = widget.kegiatan;

    if (kegiatan != null) {
      judulController.text = kegiatan.judul;
      tanggalController.text = kegiatan.tanggal;
      waktuController.text = kegiatan.waktu;
      lokasiController.text = kegiatan.lokasi;
      keteranganController.text = kegiatan.keterangan;
      status = kegiatan.status;
    }
  }

  @override
  void dispose() {
    judulController.dispose();
    tanggalController.dispose();
    waktuController.dispose();
    lokasiController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted) return;

    if (tanggal != null) {
      tanggalController.text =
          '${tanggal.year}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> pilihWaktu() async {
    final waktu = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (!mounted) return;

    if (waktu != null) {
      waktuController.text = waktu.format(context);
    }
  }

  Future<void> simpanKegiatan() async {
    if (!_formKey.currentState!.validate()) return;

    final kegiatan = KegiatanPosyandu(
      id: widget.kegiatan?.id,
      judul: judulController.text.trim(),
      tanggal: tanggalController.text.trim(),
      waktu: waktuController.text.trim(),
      lokasi: lokasiController.text.trim(),
      keterangan: keteranganController.text.trim(),
      status: status,
    );

    final provider = context.read<KegiatanProvider>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (widget.kegiatan == null) {
      await provider.tambahKegiatan(kegiatan);
    } else {
      await provider.editKegiatan(kegiatan);
    }

    if (!mounted) return;

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.kegiatan == null
              ? 'Kegiatan berhasil ditambahkan'
              : 'Kegiatan berhasil diperbarui',
        ),
        backgroundColor: pinkUtama,
      ),
    );

    navigator.pop();
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    required String pesan,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return pesan;
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: warnaTeks),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE8C5D5)),
          ),
          suffixIcon: readOnly
              ? Icon(
                  label == 'Tanggal Kegiatan'
                      ? Icons.calendar_month
                      : Icons.access_time,
                  color: pinkUtama,
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sedangEdit = widget.kegiatan != null;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Kegiatan' : 'Tambah Kegiatan',
        ),
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi Kegiatan Posyandu',
                style: TextStyle(
                  color: warnaTeks,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),

              inputField(
                label: 'Judul Kegiatan',
                controller: judulController,
                pesan: 'Judul kegiatan wajib diisi',
              ),

              inputField(
                label: 'Tanggal Kegiatan',
                controller: tanggalController,
                pesan: 'Tanggal kegiatan wajib dipilih',
                readOnly: true,
                onTap: pilihTanggal,
              ),

              inputField(
                label: 'Waktu Kegiatan',
                controller: waktuController,
                pesan: 'Waktu kegiatan wajib dipilih',
                readOnly: true,
                onTap: pilihWaktu,
              ),

              inputField(
                label: 'Lokasi Kegiatan',
                controller: lokasiController,
                pesan: 'Lokasi kegiatan wajib diisi',
              ),

              inputField(
                label: 'Keterangan',
                controller: keteranganController,
                pesan: 'Keterangan kegiatan wajib diisi',
                maxLines: 4,
              ),

              const SizedBox(height: 4),

              Text(
                'Status Kegiatan',
                style: TextStyle(
                  color: warnaTeks,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Terjadwal',
                    child: Text('Terjadwal'),
                  ),
                  DropdownMenuItem(
                    value: 'Selesai',
                    child: Text('Selesai'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      status = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: simpanKegiatan,
                  icon: const Icon(Icons.save),
                  label: Text(
                    sedangEdit ? 'Simpan Perubahan' : 'Simpan Kegiatan',
                  ),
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
  }
}
