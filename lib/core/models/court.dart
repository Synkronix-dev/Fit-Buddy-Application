import 'sport.dart';

/// A row of the `courts` table.
class Court {
  const Court({
    required this.id,
    required this.name,
    required this.sport,
    required this.lat,
    required this.lng,
    this.address,
  });

  factory Court.fromJson(Map<String, dynamic> json) => Court(
        id: json['id'] as int,
        name: json['name'] as String,
        sport: Sport.values.byName(json['sport'] as String),
        address: json['address'] as String?,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
      );

  final int id;
  final String name;
  final Sport sport;
  final String? address;
  final double lat;
  final double lng;
}
