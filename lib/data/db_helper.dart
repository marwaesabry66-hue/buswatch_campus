import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'demo_seeder.dart';

class DbHelper {
  // Singleton : une seule connexion pour toute l'application
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Future<Database>? _db;

  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'buswatch.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createTables(db, version);
        await DemoSeeder.seed(db);
      },
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bus_lines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL,
        name TEXT NOT NULL,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bus_stops (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL REFERENCES bus_lines(id),
        name TEXT NOT NULL,
        stop_order INTEGER NOT NULL,
        mins_from_prev INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        line_id INTEGER NOT NULL REFERENCES bus_lines(id),
        stop_id INTEGER NOT NULL REFERENCES bus_stops(id),
        status TEXT NOT NULL,
        crowd_level INTEGER NOT NULL CHECK (crowd_level BETWEEN 1 AND 3),
        created_at TEXT NOT NULL
      )
    ''');
  }
}
