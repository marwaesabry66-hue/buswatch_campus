import 'package:flutter/material.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../widgets/bus_widgets.dart';

class AddReportScreen extends StatefulWidget {
  final BusLine? initialLine;

  const AddReportScreen({super.key, this.initialLine});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _repo = BusRepository();
  final _formKey = GlobalKey<FormState>();

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];
  int? _lineId;
  int? _stopId;
  String _status = BusStatus.passage;
  int _crowd = 2;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _lineId = widget.initialLine?.id;
    _loadLines();
    if (_lineId != null) _loadStops(_lineId!);
  }

  Future<void> _loadLines() async {
    final lines = await _repo.getLines();
    if (!mounted) return;
    setState(() => _lines = lines);
  }

  Future<void> _loadStops(int lineId) async {
    final stops = await _repo.getStops(lineId);
    if (!mounted) return;
    setState(() {
      _stops = stops;
      _stopId = null;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final last = await _repo.getLastReport(_lineId!);
    if (!mounted) return;

    // Anti-spam : pas de nouveau signalement sur la même ligne pendant 2 minutes
    if (EtaCalculator.isAntiSpamBlocked(last?.createdAt, now)) {
      final wait = EtaCalculator.remainingSeconds(last!.createdAt, now);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Un signalement existe déjà sur cette ligne. Réessayez dans $wait s.',
          ),
        ),
      );
      setState(() => _saving = false);
      return;
    }

    await _repo.addReport(
      Report(
        lineId: _lineId!,
        stopId: _stopId!,
        status: _status,
        crowdLevel: _crowd,
        createdAt: now,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un bus')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              // ignore: deprecated_member_use
              value: _lineId,
              decoration: const InputDecoration(
                labelText: 'Ligne',
                border: OutlineInputBorder(),
              ),
              items: _lines
                  .map((l) => DropdownMenuItem<int>(
                value: l.id,
                child: Text('${l.code} — ${l.name}'),
              ))
                  .toList(),
              onChanged: (id) {
                setState(() => _lineId = id);
                if (id != null) _loadStops(id);
              },
              validator: (v) => v == null ? 'Choisissez une ligne' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              // ignore: deprecated_member_use
              value: _stopId,
              decoration: const InputDecoration(
                labelText: 'Arrêt',
                border: OutlineInputBorder(),
              ),
              items: _stops
                  .map((s) => DropdownMenuItem<int>(
                value: s.id,
                child: Text(s.name),
              ))
                  .toList(),
              onChanged: (id) => setState(() => _stopId = id),
              validator: (v) => v == null ? 'Choisissez un arrêt' : null,
            ),
            const SizedBox(height: 20),
            Text('État du bus', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: BusStatus.all
                  .map((s) => ChoiceChip(
                label: Text(s),
                selected: _status == s,
                onSelected: (_) => setState(() => _status = s),
              ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text('Affluence', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(3, (i) {
                final level = i + 1;
                return ChoiceChip(
                  label: Text('$level : ${BusStatus.crowdLabels[i]}'),
                  selected: _crowd == level,
                  onSelected: (_) => setState(() => _crowd = level),
                );
              }),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.send),
              label: const Text('Envoyer le signalement'),
            ),
          ],
        ),
      ),
    );
  }
}