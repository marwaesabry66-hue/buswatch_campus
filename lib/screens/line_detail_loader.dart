import 'dart:async';

import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

/// Charge les arrêts et le dernier signalement, puis affiche LineDetailScreen.
class LineDetailLoader extends StatefulWidget {
  final BusLine line;

  const LineDetailLoader({super.key, required this.line});

  @override
  State<LineDetailLoader> createState() => _LineDetailLoaderState();
}

class _LineDetailLoaderState extends State<LineDetailLoader> {
  final _repo = BusRepository();
  List<BusStop> _stops = [];
  Report? _last;
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Rafraîchit l'écran toutes les 5 s (compte à rebours anti-spam)
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final stops = await _repo.getStops(widget.line.id!);
    final last = await _repo.getLastReport(widget.line.id!);
    if (!mounted) return;
    setState(() {
      _stops = stops;
      _last = last;
      _loading = false;
    });
  }

  Future<void> _openReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddReportScreen(initialLine: widget.line),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.line.name)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return LineDetailScreen(
      line: widget.line,
      stops: _stops,
      lastReport: _last,
      onReportPressed: _openReport,
    );
  }
}