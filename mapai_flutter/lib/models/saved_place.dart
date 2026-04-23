import 'dart:convert';

class SavedPlace {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final DateTime savedAt;

  SavedPlace({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.savedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'lat': lat,
        'lng': lng,
        'savedAt': savedAt.toIso8601String(),
      };

  factory SavedPlace.fromMap(Map<String, dynamic> map) => SavedPlace(
        id: map['id'],
        name: map['name'],
        address: map['address'],
        lat: map['lat'],
        lng: map['lng'],
        savedAt: DateTime.parse(map['savedAt']),
      );

  String toJson() => json.encode(toMap());
  factory SavedPlace.fromJson(String source) =>
      SavedPlace.fromMap(json.decode(source));
}
