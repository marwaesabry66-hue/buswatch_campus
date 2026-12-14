import 'package:flutter/material.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';

class LineDetailScreen extends StatelessWidget {
  final BusLine line;
  final List<BusStop> stops;
  final Report? lastReport;
  final VoidCallback? onReportPressed;

  const LineDetailScreen({
    super.key,
    required this.line,
    this.stops = const [],
    this.lastReport,
    this.onReportPressed,
  });

  String _formatEta(DateTime? eta) {
    if (eta == null) return '--:--';
    final h = eta.hour.toString().padLeft(2, '0');
    final m = eta.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final etas = EtaCalculator.compute(
      stops: stops,
      report: lastReport,
      now: now,
    );

    final blocked = EtaCalculator.isAntiSpamBlocked(
      lastReport?.createdAt,
      now,
    );
    final remaining = lastReport == null
        ? 0
        : EtaCalculator.remainingSeconds(lastReport!.createdAt, now);

    return Scaffold(
      appBar: AppBar(title: Text(line.name)),
      body: Column(
        children: [
          if (blocked)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.orange.shade100,
              child: Text(
                'Veuillez patienter $remaining s avant un nouveau signalement.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          if (lastReport == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Aucun signalement récent pour cette ligne.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: etas.length,
              itemBuilder: (context, i) {
                final e = etas[i];
                return ListTile(
                  leading: Icon(
                    e.isReported
                        ? Icons.directions_bus_filled
                        : e.passed
                            ? Icons.check_circle_outline
                            : Icons.radio_button_unchecked,
                    color: e.isReported
                        ? Colors.blue
                        : e.passed
                            ? Colors.grey
                            : Colors.green,
                  ),
                  title: Text(e.stop.name),
                  subtitle: e.passed
                      ? const Text('Déjà passé')
                      : e.isReported
                          ? const Text('Bus signalé ici')
                          : null,
                  trailing: Text(
                    _formatEta(e.eta),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: blocked ? null : onReportPressed,
        icon: const Icon(Icons.add),
        label: const Text('Signaler'),
      ),
    );
  }
}