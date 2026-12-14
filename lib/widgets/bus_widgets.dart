import 'package:flutter/material.dart';

Color colorFromHex(String hex) {
  final clean = hex.replaceFirst('#', '');
  return Color(int.parse('FF$clean', radix: 16));
}

String formatHm(DateTime d) {
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class BusStatus {
  static const passage = 'PASSAGE';
  static const complet = 'COMPLET';
  static const retard = 'RETARD';
  static const panne = 'PANNE';
  static const all = [passage, complet, retard, panne];
  static const crowdLabels = ['Faible', 'Moyenne', 'Élevée'];
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case BusStatus.passage:
        return Colors.green;
      case BusStatus.complet:
        return Colors.orange;
      case BusStatus.retard:
        return Colors.amber.shade800;
      case BusStatus.panne:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status),
      backgroundColor: _color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: _color, fontWeight: FontWeight.bold),
      visualDensity: VisualDensity.compact,
    );
  }
}