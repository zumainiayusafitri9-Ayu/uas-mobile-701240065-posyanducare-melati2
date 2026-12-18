
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/kegiatan_posyandu.dart';

class KegiatanProvider extends ChangeNotifier {
  List<KegiatanPosyandu> _daftarKegiatan = [];

  List<KegiatanPosyandu> get daftarKegiatan => _daftarKegiatan;

  bool _sedangMemuat = false;
  bool get sedangMemuat => _sedangMemuat;

  String? _pesanError;
  String? get pesanError => _pesanError;

  // Mengambil seluruh data kegiatan
  Future<void> ambilSemuaKegiatan() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;

      final hasil = await db.query(
        'kegiatan_posyandu',
        orderBy: 'tanggal ASC',
      );

      _daftarKegiatan = hasil
          .map((data) => KegiatanPosyandu.fromMap(data))
          .toList();
    } catch (e) {
      _pesanError = 'Gagal mengambil data kegiatan.';
      debugPrint('Gagal mengambil kegiatan: $e');
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  // Menambahkan kegiatan
  Future<void> tambahKegiatan(KegiatanPosyandu kegiatan) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'kegiatan_posyandu',
      kegiatan.toMap(),
    );

    await ambilSemuaKegiatan();
  }

  // Mengedit kegiatan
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

  // Menghapus kegiatan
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
