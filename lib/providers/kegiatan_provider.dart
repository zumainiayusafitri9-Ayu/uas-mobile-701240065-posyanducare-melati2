import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/kegiatan_posyandu.dart';

class KegiatanProvider extends ChangeNotifier {
  List<KegiatanPosyandu> daftarKegiatan = [];

  bool sedangMemuat = false;

  Future<void> ambilSemuaKegiatan() async {
    sedangMemuat = true;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;

      final hasil = await db.query(
        'kegiatan_posyandu',
        orderBy: 'tanggal ASC',
      );

      daftarKegiatan = hasil
          .map((data) => KegiatanPosyandu.fromMap(data))
          .toList();
    } catch (e) {
      debugPrint('Gagal mengambil kegiatan: $e');
    }

    sedangMemuat = false;
    notifyListeners();
  }

  Future<void> tambahKegiatan(KegiatanPosyandu kegiatan) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'kegiatan_posyandu',
      kegiatan.toMap(),
    );

    await ambilSemuaKegiatan();
  }

  Future<void> editKegiatan(KegiatanPosyandu kegiatan) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'kegiatan_posyandu',
      kegiatan.toMap(),
      where: 'id = ?',
      whereArgs: [kegiatan.id],
    );

    await ambilSemuaKegiatan();
  }

  Future<void> hapusKegiatan(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'kegiatan_posyandu',
      where: 'id = ?',
      whereArgs: [id],
    );

    await ambilSemuaKegiatan();
  }
}