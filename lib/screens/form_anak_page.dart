
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anak.dart';
import '../providers/anak_provider.dart';

class FormAnakPage extends StatefulWidget {
  final Anak? anak;

  const FormAnakPage({
    super.key,
    this.anak,
  });

  @override
  State<FormAnakPage> createState() => _FormAnakPageState();
}

class _FormAnakPageState extends State<FormAnakPage> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _ayahController = TextEditingController();
  final _ibuController = TextEditingController();
  final _alamatController = TextEditingController();

  DateTime? _tanggalLahir;
  String? _jenisKelamin;
  bool _isSaving = false;

  bool get sedangEdit => widget.anak != null;

  @override
  void initState() {
    super.initState();

    final anak = widget.anak;

    if (anak != null) {
      _namaController.text = anak.namaAnak;
      _ayahController.text = anak.namaAyah;
      _ibuController.text = anak.namaIbu;
      _alamatController.text = anak.alamat;
      _tanggalLahir = DateTime.tryParse(anak.tanggalLahir);
      _jenisKelamin = anak.jenisKelamin;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _ayahController.dispose();
    _ibuController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir Anak',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (!mounted) return;

    if (tanggal != null) {
      setState(() {
        _tanggalLahir = tanggal;
      });
    }
  }

  Future<void> simpanData() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal lahir wajib dipilih.'),
        ),
      );
      return;
    }

    if (_jenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jenis kelamin wajib dipilih.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final anak = Anak(
        id: widget.anak?.id,
        namaAnak: _namaController.text.trim(),
        tanggalLahir:
            '${_tanggalLahir!.year}-${_tanggalLahir!.month.toString().padLeft(2, '0')}-${_tanggalLahir!.day.toString().padLeft(2, '0')}',
        jenisKelamin: _jenisKelamin!,
        namaAyah: _ayahController.text.trim(),
        namaIbu: _ibuController.text.trim(),
        alamat: _alamatController.text.trim(),
      );

      final provider = context.read<AnakProvider>();

      if (sedangEdit) {
        await provider.editAnak(anak);
      } else {
        await provider.tambahAnak(anak);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sedangEdit
                ? 'Data anak berhasil diperbarui!'
                : 'Data anak berhasil disimpan!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? validasiNama(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }

    if (RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
      return '$label tidak boleh hanya berisi angka';
    }

    if (value.trim().length < 2) {
      return '$label minimal 2 karakter';
    }

    return null;
  }

  Widget buatInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool hanyaNama = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.pink),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: (value) {
          if (hanyaNama) {
            return validasiNama(value, label);
          }

          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Data Anak' : 'Tambah Data Anak',
        ),
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              sedangEdit
                  ? 'Perbarui Identitas Bayi dan Balita'
                  : 'Identitas Bayi dan Balita',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            buatInput(
              label: 'Nama Lengkap Anak',
              controller: _namaController,
              icon: Icons.child_care,
              hanyaNama: true,
            ),

            InkWell(
              onTap: pilihTanggal,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tanggal Lahir',
                  prefixIcon: const Icon(
                    Icons.calendar_today,
                    color: Colors.pink,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                child: Text(
                  _tanggalLahir == null
                      ? 'Pilih tanggal lahir'
                      : '${_tanggalLahir!.day}/${_tanggalLahir!.month}/${_tanggalLahir!.year}',
                ),
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Jenis Kelamin',
                prefixIcon: const Icon(
                  Icons.person,
                  color: Colors.pink,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              initialValue: _jenisKelamin,
              items: const [
                DropdownMenuItem(
                  value: 'Laki-laki',
                  child: Text('Laki-laki'),
                ),
                DropdownMenuItem(
                  value: 'Perempuan',
                  child: Text('Perempuan'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _jenisKelamin = value;
                });
              },
              validator: (value) =>
                  value == null ? 'Pilih jenis kelamin' : null,
            ),

            const SizedBox(height: 20),

            const Text(
              'Data Orang Tua',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            buatInput(
              label: 'Nama Ayah',
              controller: _ayahController,
              icon: Icons.person_outline,
              hanyaNama: true,
            ),

            buatInput(
              label: 'Nama Ibu',
              controller: _ibuController,
              icon: Icons.person_outline,
              hanyaNama: true,
            ),

            buatInput(
              label: 'Alamat',
              controller: _alamatController,
              icon: Icons.home_outlined,
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : simpanData,
                icon: const Icon(Icons.save),
                label: Text(
                  _isSaving
                      ? 'Menyimpan...'
                      : sedangEdit
                          ? 'Simpan Perubahan'
                          : 'Simpan Data',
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
          ],
        ),
      ),
    );
  }
}
