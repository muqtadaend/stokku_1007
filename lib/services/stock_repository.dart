import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/stock_item.dart';
import '../models/stock_log.dart';

/// Kontrak penyimpanan stok. Dibuat abstrak agar bisa diganti fake saat test.
abstract class StockRepository {
  Future<List<StockItem>> getAll();
  Future<StockItem> insert(StockItem item);
  Future<void> update(StockItem item);
  Future<void> delete(int id);
  Future<List<StockLog>> getLogs();
  Future<void> insertLog(StockLog log);
}

/// Implementasi dengan SQLite (sqflite). Versi database: 1.
///
/// stok(id, product_id UNIQUE, nama, kategori, image_url, jumlah,
///      harga_jual, updated_at)
/// riwayat(id, stok_id, nama, tipe, jumlah, catatan, tanggal)
class SqliteStockRepository implements StockRepository {
  static const int dbVersion = 1;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'stokku.db');
    return openDatabase(
      path,
      version: dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE stok (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL UNIQUE,
            nama TEXT NOT NULL,
            kategori TEXT NOT NULL,
            image_url TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            harga_jual REAL NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE riwayat (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            stok_id INTEGER NOT NULL,
            nama TEXT NOT NULL,
            tipe TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            catatan TEXT NOT NULL,
            tanggal INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  @override
  Future<List<StockItem>> getAll() async {
    final db = await _database;
    final rows = await db.query('stok', orderBy: 'nama ASC');
    return rows.map(StockItem.fromMap).toList();
  }

  @override
  Future<StockItem> insert(StockItem item) async {
    final db = await _database;
    final id = await db.insert('stok', item.toMap());
    return item.copyWith(id: id);
  }

  @override
  Future<void> update(StockItem item) async {
    final db = await _database;
    await db.update('stok', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete('stok', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<StockLog>> getLogs() async {
    final db = await _database;
    final rows = await db.query('riwayat', orderBy: 'tanggal DESC', limit: 200);
    return rows.map(StockLog.fromMap).toList();
  }

  @override
  Future<void> insertLog(StockLog log) async {
    final db = await _database;
    await db.insert('riwayat', log.toMap());
  }
}
