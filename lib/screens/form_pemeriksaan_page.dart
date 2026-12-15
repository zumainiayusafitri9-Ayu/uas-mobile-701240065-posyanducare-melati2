
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/anak.dart';
import '../models/pemeriksaan.dart';
import '../providers/pemeriksaan_provider.dart';

class FormPemeriksaanPage extends StatefulWidget {
  final Anak anak;
  final Pemeriksaan? pemeriksaan;

  const FormPemeriksaanPage({
    super.key,
    required this.anak,
    this.pemeriksaan,
  });

  @override
  State<FormPemeriksaanPage> createState() =>
      _FormPemeriksaanPageState();
}

class _FormPemeriksaanPageState
    extends State<FormPemeriksaanPage> {
  final _formKey = GlobalKey<FormState>();

  final _beratController = TextEditingController();
  final _tinggiController = TextEditingController();
  final _lingkarKepalaController = TextEditingController();

  DateTime _tanggalPemeriksaan = DateTime.now();

  bool _isSaving = false;

  bool get sedangEdit => widget.pemeriksaan != null;

  @override
  void initState() {
    super.initState();

    final data = widget.pemeriksaan;

    if (data != null) {
      _beratController.text = data.beratBadan.toString();
      _tinggiController.text = data.tinggiBadan.toString();
      _lingkarKepalaController.text =
          data.lingkarKepala.toString();

      _tanggalPemeriksaan =
          DateTime.parse(data.tanggalPemeriksaan);
    }
  }

  @override
  void dispose() {
    _beratController.dispose();
    _tinggiController.dispose();
    _lingkarKepalaController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggalPemeriksaan,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (tanggal != null) {
      setState(() {
        _tanggalPemeriksaan = tanggal;
      });
    }
  }

  Future<void> simpanPemeriksaan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final pemeriksaan = Pemeriksaan(
        id: widget.pemeriksaan?.id,
        anakId: widget.anak.id!,
        tanggalPemeriksaan:
            _tanggalPemeriksaan.toIso8601String(),
        beratBadan: double.parse(
          _beratController.text.replaceAll(',', '.'),
        ),
        tinggiBadan: double.parse(
          _tinggiController.text.replaceAll(',', '.'),
        ),
        lingkarKepala: double.parse(
          _lingkarKepalaController.text.replaceAll(',', '.'),
        ),
      );

      final provider = context.read<PemeriksaanProvider>();

      if (sedangEdit) {
        await provider.editPemeriksaan(pemeriksaan);
      } else {
        await provider.tambahPemeriksaan(pemeriksaan);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sedangEdit
                ? 'Pemeriksaan berhasil diperbarui'
                : 'Data pemeriksaan berhasil disimpan',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pemeriksaan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget inputAngka({
    required String label,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label wajib diisi';
        }

        final angka = double.tryParse(
          value.trim().replaceAll(',', '.'),
        );

        if (angka == null || !angka.isFinite || angka <= 0) {
          return 'Masukkan angka yang valid';
        }

        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          sedangEdit ? 'Edit Pemeriksaan' : 'Tambah Pemeriksaan',
        ),
        backgroundColor: Colors.pink.shade300,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data Anak',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                initialValue: widget.anak.namaAnak,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Nama Anak',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Hasil Pemeriksaan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              InkWell(
                onTap: pilihTanggal,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Pemeriksaan',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                  child: Text(
                    '${_tanggalPemeriksaan.day.toString().padLeft(2, '0')}-'
                    '${_tanggalPemeriksaan.month.toString().padLeft(2, '0')}-'
                    '${_tanggalPemeriksaan.year}',
                  ),
                ),
              ),

              const SizedBox(height: 16),

              inputAngka(
                label: 'Berat Badan (kg)',
                controller: _beratController,
              ),

              const SizedBox(height: 16),

              inputAngka(
                label: 'Tinggi Badan (cm)',
                controller: _tinggiController,
              ),

              const SizedBox(height: 16),

              inputAngka(
                label: 'Lingkar Kepala (cm)',
                controller: _lingkarKepalaController,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed:
                      _isSaving ? null : simpanPemeriksaan,
                  icon: const Icon(Icons.save),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : sedangEdit
                            ? 'Simpan Perubahan'
                            : 'Simpan Pemeriksaan',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade300,
                    foregroundColor: Colors.white,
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
