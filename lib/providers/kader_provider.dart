
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/kader.dart';

class KaderProvider extends ChangeNotifier {
  List<Kader> _daftarKader = [];

  List<Kader> get daftarKader => _daftarKader;

  Future<void> ambilDataKader() async {
    final db = await DatabaseHelper.instance.database;

    final hasil = await db.query(
      'kader',
      orderBy: 'id ASC',
    );

    _daftarKader = hasil.map((data) => Kader.fromMap(data)).toList();

    notifyListeners();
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
