import '../models/bus_stop.dart';
import '../models/report.dart';

class StopEta {
  final BusStop stop;
  final DateTime? eta;
  final bool passed;
  final bool isReported;

  const StopEta({
    required this.stop,
    this.eta,
    this.passed = false,
    this.isReported = false,
  });
}

class EtaCalculator {
  static const Duration antiSpamWindow = Duration(minutes: 2);
  static const Duration reportMaxAge = Duration(minutes: 60);
  
  static List<StopEta> compute({
    required List<BusStop> stops,
    Report? report,
    DateTime? now,
  }) {
    final isRecent = report != null &&
        (now == null || now.difference(report.createdAt) <= reportMaxAge);
    final reportedIndex = (report == null || !isRecent)
        ? -1
        : stops.indexWhere((s) => s.id == report.stopId);

    if (report == null || reportedIndex == -1) {
      return [for (final s in stops) StopEta(stop: s)];
    }

    final Report rep = report;
    final result = <StopEta>[];
    var current = rep.createdAt;
    for (var i = 0; i < stops.length; i++) {
      final stop = stops[i];
      if (i < reportedIndex) {
        result.add(StopEta(stop: stop, passed: true));
      } else if (i == reportedIndex) {
        result.add(StopEta(stop: stop, eta: rep.createdAt, isReported: true));
      } else {
        current = current.add(Duration(minutes: stop.minsFromPrev));
        result.add(StopEta(stop: stop, eta: current));
      }
    }
    return result;
  }

  static bool isAntiSpamBlocked(DateTime? lastReportAt, DateTime now) {
    return lastReportAt != null &&
        now.difference(lastReportAt) < antiSpamWindow;
  }

  static int remainingSeconds(DateTime lastReportAt, DateTime now) {
    final left = antiSpamWindow - now.difference(lastReportAt);
    return left.isNegative ? 0 : left.inSeconds;
  }
}