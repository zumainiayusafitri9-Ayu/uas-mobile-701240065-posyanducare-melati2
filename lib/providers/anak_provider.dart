
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/anak.dart';

class AnakProvider extends ChangeNotifier {
  List<Anak> _daftarAnak = [];
  List<Anak> _hasilPencarian = [];

  List<Anak> get daftarAnak => _daftarAnak;
  List<Anak> get hasilPencarian => _hasilPencarian;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _kataKunci = '';
  String get kataKunci => _kataKunci;

  // Mengambil semua data anak
  Future<void> ambilSemuaAnak() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;

      final hasil = await db.query(
        'anak',
        orderBy: 'nama_anak ASC',
      );

      _daftarAnak = hasil
          .map((data) => Anak.fromMap(data))
          .toList();

      cariAnak(_kataKunci);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mencari anak berdasarkan nama
  void cariAnak(String kataKunci) {
    _kataKunci = kataKunci;

    if (kataKunci.trim().isEmpty) {
      _hasilPencarian = List.from(_daftarAnak);
    } else {
      _hasilPencarian = _daftarAnak.where((anak) {
        return anak.namaAnak
            .toLowerCase()
            .contains(kataKunci.trim().toLowerCase());
      }).toList();
    }

    notifyListeners();
  }

  // Menambahkan data anak
  Future<void> tambahAnak(Anak anak) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('anak', anak.toMap());
    await ambilSemuaAnak();
  }

  // Mengedit data anak
  Future<void> editAnak(Anak anak) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'anak',
      anak.toMap(),
      where: 'id = ?',
      whereArgs: [anak.id],
    );

    await ambilSemuaAnak();
  }

  // Menghapus data anak
  Future<void> hapusAnak(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'anak',
      where: 'id = ?',
      whereArgs: [id],
    );

    await ambilSemuaAnak();
  }
}
