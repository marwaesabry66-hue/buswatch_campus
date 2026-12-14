import 'package:flutter_test/flutter_test.dart';
import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';

void main() {
  final List<BusStop> stops = [
    BusStop(id: 1, lineId: 1, name: 'Gare', stopOrder: 1, minsFromPrev: 0),
    BusStop(id: 2, lineId: 1, name: 'Centre-Ville', stopOrder: 2, minsFromPrev: 5),
    BusStop(id: 3, lineId: 1, name: 'Bibliothèque', stopOrder: 3, minsFromPrev: 6),
    BusStop(id: 4, lineId: 1, name: 'Cité Universitaire', stopOrder: 4, minsFromPrev: 8),
    BusStop(id: 5, lineId: 1, name: 'Faculté des Sciences', stopOrder: 5, minsFromPrev: 4),
  ];

  final report = Report(
    lineId: 1,
    stopId: 2,
    status: 'PASSAGE',
    crowdLevel: 2,
    createdAt: DateTime(2026, 12, 13, 8, 10),
  );

  test('ETA cumulatif depuis le signalement (exemple du cahier)', () {
    final r = EtaCalculator.compute(
      stops: stops,
      report: report,
      now: DateTime(2026, 12, 13, 8, 11),
    );
    expect(r[0].passed, true);
    expect(r[1].isReported, true);
    expect(r[2].eta, DateTime(2026, 12, 13, 8, 16));
    expect(r[3].eta, DateTime(2026, 12, 13, 8, 24));
    expect(r[4].eta, DateTime(2026, 12, 13, 8, 28));
  });

  test('sans signalement : aucun ETA', () {
    final r = EtaCalculator.compute(stops: stops);
    expect(r.every((e) => e.eta == null && !e.passed), true);
  });

  test('signalement de plus de 60 min ignoré', () {
    final r = EtaCalculator.compute(
      stops: stops,
      report: report,
      now: DateTime(2026, 12, 13, 10, 0),
    );
    expect(r.every((e) => e.eta == null), true);
  });

  test('anti-spam bloque pendant 2 minutes', () {
    final last = DateTime(2026, 12, 13, 8, 10);
    expect(EtaCalculator.isAntiSpamBlocked(last, DateTime(2026, 12, 13, 8, 11)), true);
    expect(EtaCalculator.isAntiSpamBlocked(last, DateTime(2026, 12, 13, 8, 12)), false);
    expect(EtaCalculator.isAntiSpamBlocked(null, DateTime(2026, 12, 13, 8, 12)), false);
  });
}