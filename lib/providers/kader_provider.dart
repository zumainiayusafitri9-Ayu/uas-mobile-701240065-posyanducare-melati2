
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/kader.dart';

class KaderProvider extends ChangeNotifier {
  List<Kader> _daftarKader = [];

  List<Kader> get daftarKader => _daftarKader;

  bool _sedangMemuat = false;
  bool get sedangMemuat => _sedangMemuat;

  String? _pesanError;
  String? get pesanError => _pesanError;

  Future<void> ambilDataKader() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;

      final hasil = await db.query(
        'kader',
        orderBy: 'id ASC',
      );

      _daftarKader =
          hasil.map((data) => Kader.fromMap(data)).toList();
    } catch (e) {
      _pesanError = 'Gagal mengambil data kader.';
      debugPrint('Gagal mengambil data kader: $e');
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  Future<void> tambahKader(String nama) async {
    final db = await DatabaseHelper.instance.database;

    await db.insert(
      'kader',
      {'nama_kader': nama.trim()},
    );

    await ambilDataKader();
  }

  Future<void> editKader(int id, String nama) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'kader',
      {'nama_kader': nama.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );

    await ambilDataKader();
  }

  Future<void> hapusKader(int id) async {
    final db = await DatabaseHelper.instance.database;

    await db.delete(
      'kader',
      where: 'id = ?',
      whereArgs: [id],
    );

    await ambilDataKader();
  }
}
