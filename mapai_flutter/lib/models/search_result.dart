class SearchResult {
  final String displayName;
  final String shortName;
  final double lat;
  final double lng;
  final String type;

  SearchResult({
    required this.displayName,
    required this.shortName,
    required this.lat,
    required this.lng,
    required this.type,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    final displayName = json['display_name'] as String? ?? '';
    final parts = displayName.split(',');
    final shortName = parts.isNotEmpty ? parts[0].trim() : displayName;
    return SearchResult(
      displayName: displayName,
      shortName: shortName,
      lat: double.tryParse(json['lat']?.toString() ?? '0') ?? 0,
      lng: double.tryParse(json['lon']?.toString() ?? '0') ?? 0,
      type: json['type'] as String? ?? 'place',
    );
  }
}
