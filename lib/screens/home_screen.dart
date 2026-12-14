import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../widgets/bus_widgets.dart';
import 'add_report_screen.dart';
import 'line_detail_loader.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = BusRepository();
  final _searchCtrl = TextEditingController();

  List<BusLine> _lines = [];
  final Map<int, List<BusStop>> _stopsByLine = {};
  List<Report> _recent = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final lines = await _repo.getLines();
    final stopsMap = <int, List<BusStop>>{};
    for (final l in lines) {
      stopsMap[l.id!] = await _repo.getStops(l.id!);
    }
    final recent = await _repo.getRecentReports(limit: 5);
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _stopsByLine
        ..clear()
        ..addAll(stopsMap);
      _recent = recent;
      _loading = false;
    });
  }

  // Recherche par nom/code de ligne ou par nom d'arrêt
  List<BusLine> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _lines;
    return _lines.where((l) {
      final inLine =
          l.code.toLowerCase().contains(q) || l.name.toLowerCase().contains(q);
      final inStops = (_stopsByLine[l.id] ?? [])
          .any((s) => s.name.toLowerCase().contains(q));
      return inLine || inStops;
    }).toList();
  }

  String _lineCode(int lineId) {
    for (final l in _lines) {
      if (l.id == lineId) return l.code;
    }
    return '?';
  }

  String _stopName(int stopId) {
    for (final stops in _stopsByLine.values) {
      for (final s in stops) {
        if (s.id == stopId) return s.name;
      }
    }
    return '?';
  }

  Future<void> _openLine(BusLine line) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LineDetailLoader(line: line)),
    );
    _load();
  }

  Future<void> _openAddReport() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddReportScreen()),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final lines = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('BusWatch Campus')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddReport,
        icon: const Icon(Icons.add_alert),
        label: const Text('Signaler un bus'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Rechercher une ligne ou un arrêt',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text('Lignes',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            if (lines.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Aucune ligne trouvée.'),
              ),
            ...lines.map(
                  (line) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colorFromHex(line.colorHex),
                    child: Text(
                      line.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  title: Text(line.name),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openLine(line),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Derniers signalements',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            if (_recent.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Aucun signalement pour le moment.'),
              ),
            ..._recent.map(
                  (r) => ListTile(
                dense: true,
                leading: const Icon(Icons.directions_bus),
                title: Text(
                    '${_lineCode(r.lineId)} · ${_stopName(r.stopId)}'),
                subtitle: Text(
                  '${formatHm(r.createdAt)} · affluence ${r.crowdLevel}/3',
                ),
                trailing: StatusBadge(status: r.status),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}