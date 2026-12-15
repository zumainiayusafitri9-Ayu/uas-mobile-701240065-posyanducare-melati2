
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/pemeriksaan.dart';

class PemeriksaanProvider extends ChangeNotifier {
  List<Pemeriksaan> _daftarPemeriksaan = [];

  List<Pemeriksaan> get daftarPemeriksaan => _daftarPemeriksaan;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Mengambil riwayat pemeriksaan berdasarkan anak
  Future<void> ambilPemeriksaan(int anakId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;

      final hasil = await db.query(
        'pemeriksaan',
        where: 'anak_id = ?',
        whereArgs: [anakId],
        orderBy: 'tanggal_pemeriksaan DESC',
      );

      _daftarPemeriksaan = hasil
          .map((data) => Pemeriksaan.fromMap(data))
          .toList();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan pemeriksaan
  Future<void> tambahPemeriksaan(Pemeriksaan pemeriksaan) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'pemeriksaan',
      pemeriksaan.toMap(),
    );

    await ambilPemeriksaan(pemeriksaan.anakId);
  }

  // Mengedit pemeriksaan
  Future<void> editPemeriksaan(Pemeriksaan pemeriksaan) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'pemeriksaan',
      pemeriksaan.toMap(),
      where: 'id = ?',
      whereArgs: [pemeriksaan.id],
    );

    await ambilPemeriksaan(pemeriksaan.anakId);
  }

  // Menghapus pemeriksaan
  Future<void> hapusPemeriksaan(int id, int anakId) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'pemeriksaan',
      where: 'id = ?',
      whereArgs: [id],
    );

    await ambilPemeriksaan(anakId);
  }
}
