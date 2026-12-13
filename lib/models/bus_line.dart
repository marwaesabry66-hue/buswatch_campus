class BusLine {
  final int? id;
  final String code; // ex: "L12"
  final String name; // trajet
  final String colorHex; // ex: "#1E6FB8"

  BusLine({
    this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'code': code,
        'name': name,
        'color_hex': colorHex,
      };

  factory BusLine.fromMap(Map<String, dynamic> map) => BusLine(
        id: map['id'] as int?,
        code: map['code'] as String,
        name: map['name'] as String,
        colorHex: map['color_hex'] as String,
      );
}
