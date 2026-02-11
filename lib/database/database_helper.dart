import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('perpustakaan.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }
  

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nis TEXT,
        nama TEXT,
        username TEXT,
        password TEXT,
        is_admin INTEGER,
        is_active INTEGER DEFAULT 1
      )
    ''');

    await db.insert('users', {
      'nis': '0000',
      'nama': 'Admin',
      'username': 'admin',
      'password': 'admin123',
      'is_admin': 1,
    });

    await db.execute('''
      CREATE TABLE buku (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT,
        pengarang TEXT,
        stok INTEGER,
        is_rekomendasi INTEGER,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        buku_id INTEGER,
        tanggal_pinjam TEXT,
        tanggal_kembali TEXT,
        status TEXT,
        denda INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE event (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT,
        deskripsi TEXT,
        tanggal TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE setting (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        lama_pinjam INTEGER,
        max_pinjam INTEGER,
        denda_per_hari INTEGER,
        blokir_user INTEGER DEFAULT 0
      )
    ''');
  }
}
