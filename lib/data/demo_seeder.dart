import 'package:sqflite/sqflite.dart';

import '../models/bus_line.dart';
import '../models/bus_stop.dart';

class DemoSeeder {
  static Future<void> seed(Database db) async {
    // code, trajet, couleur, arrêts (nom, minutes depuis l'arrêt précédent)
    await _addLine(db, 'L12', 'Gare - Campus Universitaire', '#1E6FB8', [
      ('Gare Routière', 0),
      ('Centre-Ville', 5),
      ('Bibliothèque', 6),
      ('Cité Universitaire', 8),
      ('Faculté des Sciences', 4),
    ]);

    await _addLine(db, 'L1', 'Gare - Centre-Ville - EST Nador', '#2BAE9E', [
      ('Gare', 0),
      ('Place Centrale', 4),
      ('Centre-Ville', 3),
      ('Hôpital', 6),
      ('Lycée', 5),
      ('EST Nador', 7),
    ]);

    await _addLine(db, 'L2', 'Marché - Faculté', '#F29130', [
      ('Marché', 0),
      ('Poste', 3),
      ('Stade', 5),
      ('Quartier Administratif', 4),
      ('Faculté', 8),
    ]);

    await _addLine(db, 'L3', 'Corniche - Cité Universitaire', '#7E57C2', [
      ('Corniche', 0),
      ('Port', 4),
      ('Mairie', 5),
      ('Centre-Ville', 3),
      ('Parc', 4),
      ('Résidence', 6),
      ('Cité Universitaire', 5),
    ]);
  }

  static Future<void> _addLine(
    Database db,
    String code,
    String name,
    String colorHex,
    List<(String, int)> stops,
  ) async {
    final lineId = await db.insert(
      'bus_lines',
      BusLine(code: code, name: name, colorHex: colorHex).toMap(),
    );

    for (var i = 0; i < stops.length; i++) {
      final (stopName, minutes) = stops[i];
      await db.insert(
        'bus_stops',
        BusStop(
          lineId: lineId,
          name: stopName,
          stopOrder: i + 1,
          minsFromPrev: minutes,
        ).toMap(),
      );
    }
  }
}
