import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalQueueService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'waiting_room.db');
    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE clients(
          id TEXT PRIMARY KEY,
          name TEXT,
          note TEXT,
          lat REAL,
          lng REAL,
          waiting_room_id TEXT,
          createdAt TEXT
        )
      ''');
    });
  }

  Future<void> insertClient(Map<String, dynamic> client) async {
    final db = await database;
    await db.insert('clients', client);
  }
}
