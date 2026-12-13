import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final repo = BusRepository();

  setUpAll(() async {
    // SQLite sur PC, sans téléphone
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // Repartir d'une base vide
    await deleteDatabase(join(await getDatabasesPath(), 'buswatch.db'));
  });

  test('4 lignes avec leurs arrêts', () async {
    final lines = await repo.getLines();
    expect(lines.length, 4);

    final counts = <int>[];
    for (final line in lines) {
      counts.add((await repo.getStops(line.id!)).length);
    }
    expect(counts, [5, 6, 5, 7]);
  });

  test('ajouter puis relire un signalement', () async {
    await repo.addReport(Report(
      lineId: 1,
      stopId: 2,
      status: 'PASSAGE',
      crowdLevel: 2,
      createdAt: DateTime.now(),
    ));

    final last = await repo.getLastReport(1);
    expect(last?.status, 'PASSAGE');
    expect(last?.stopId, 2);
  });
}
