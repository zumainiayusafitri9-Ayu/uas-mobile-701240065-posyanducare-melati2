
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('posyanducare.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE anak (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_anak TEXT NOT NULL,
        tanggal_lahir TEXT NOT NULL,
        jenis_kelamin TEXT NOT NULL,
        nama_ayah TEXT NOT NULL,
        nama_ibu TEXT NOT NULL,
        alamat TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE pemeriksaan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        anak_id INTEGER NOT NULL,
        tanggal_pemeriksaan TEXT NOT NULL,
        berat_badan REAL NOT NULL,
        tinggi_badan REAL NOT NULL,
        lingkar_kepala REAL NOT NULL,
        FOREIGN KEY (anak_id) REFERENCES anak (id)
      )
    ''');

    await _buatTabelKegiatan(db);
    await _buatTabelKader(db);
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE pemeriksaan
        ADD COLUMN lingkar_kepala REAL NOT NULL DEFAULT 0
      ''');
    }

    if (oldVersion < 3) {
      await _buatTabelKegiatan(db);
    }

    if (oldVersion < 4) {
      await _buatTabelKader(db);
    }
  }

  Future<void> _buatTabelKegiatan(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kegiatan_posyandu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        waktu TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        keterangan TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Terjadwal'
      )
    ''');
  }

  Future<void> _buatTabelKader(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS kader (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_kader TEXT NOT NULL UNIQUE
      )
    ''');

    await db.insert(
      'kader',
      {'nama_kader': 'Umi Kalsum Nasution'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}
