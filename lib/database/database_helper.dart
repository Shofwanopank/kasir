import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaksi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'roti_mustika.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transaksi(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        total INTEGER NOT NULL,
        bayar INTEGER NOT NULL,
        kembali INTEGER NOT NULL,
        items TEXT NOT NULL
      )
    ''');
  }

  // Simpan transaksi
  Future<int> insertTransaksi(Transaksi transaksi) async {
    Database db = await database;
    return await db.insert('transaksi', transaksi.toMap());
  }

  // Ambil semua transaksi
  Future<List<Transaksi>> getAllTransaksi() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'transaksi',
      orderBy: 'tanggal DESC',
    );
    return List.generate(maps.length, (i) => Transaksi.fromMap(maps[i]));
  }

  // Filter berdasarkan tanggal
  Future<List<Transaksi>> getTransaksiByDate(DateTime date) async {
    Database db = await database;
    String startDate = DateTime(date.year, date.month, date.day).toIso8601String();
    String endDate = DateTime(date.year, date.month, date.day + 1).toIso8601String();
    
    List<Map<String, dynamic>> maps = await db.query(
      'transaksi',
      where: 'tanggal >= ? AND tanggal < ?',
      whereArgs: [startDate, endDate],
      orderBy: 'tanggal DESC',
    );
    return List.generate(maps.length, (i) => Transaksi.fromMap(maps[i]));
  }

  // Hapus semua (untuk testing)
  Future<void> deleteAll() async {
    Database db = await database;
    await db.delete('transaksi');
  }
}