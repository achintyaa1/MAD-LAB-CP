import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/search_result.dart';

class GeocodingService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';
  static const Map<String, String> _headers = {
    'User-Agent': 'MapAI-Flutter/1.0',
    'Accept': 'application/json',
  };

  /// Forward geocode: text → [SearchResult]
  static Future<List<SearchResult>> search(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
        '$_baseUrl/search?q=${Uri.encodeComponent(query)}&format=json&limit=6&addressdetails=1');
    try {
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => SearchResult.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Reverse geocode: lat/lng → display name
  static Future<String> reverse(double lat, double lng) async {
    final uri = Uri.parse(
        '$_baseUrl/reverse?lat=$lat&lon=$lng&format=json');
    try {
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['display_name'] as String? ?? 'Unknown location';
      }
    } catch (_) {}
    return 'Unknown location';
  }
}
