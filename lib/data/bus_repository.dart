import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'db_helper.dart';

class BusRepository {
  Future<List<BusLine>> getLines() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('bus_lines', orderBy: 'id');
    return rows.map(BusLine.fromMap).toList();
  }

  Future<List<BusStop>> getStops(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  Future<List<Report>> getRecentReports({int limit = 10}) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'reports',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(Report.fromMap).toList();
  }

  // Dernier signalement d'une ligne (pour l'ETA et l'anti-spam)
  Future<Report?> getLastReport(int lineId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  Future<int> addReport(Report report) async {
    final db = await DbHelper.instance.database;
    return db.insert('reports', report.toMap());
  }
}
