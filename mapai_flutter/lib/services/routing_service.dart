import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  static const String _osrmBase = 'https://router.project-osrm.org/route/v1';
  static const Map<String, String> _headers = {
    'User-Agent': 'MapAI-Flutter/1.0',
  };

  static String _profile(String mode) {
    switch (mode) {
      case 'bike':
        return 'bike';
      case 'walk':
        return 'foot';
      default:
        return 'driving';
    }
  }

  static Future<RouteResult?> getRoute({
    required LatLng from,
    required LatLng to,
    required String mode,
  }) async {
    final profile = _profile(mode);
    final url = Uri.parse(
      '$_osrmBase/$profile/${from.longitude},${from.latitude};'
      '${to.longitude},${to.latitude}'
      '?overview=full&geometries=geojson&steps=true',
    );
    try {
      final response = await http.get(url, headers: _headers);
      if (response.statusCode != 200) return null;
      final data = json.decode(response.body);
      if (data['code'] != 'Ok') return null;

      final route = data['routes'][0];
      final coords = (route['geometry']['coordinates'] as List)
          .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();
      final distance = (route['distance'] as num).toDouble();
      final duration = (route['duration'] as num).toDouble();
      final steps = (route['legs'][0]['steps'] as List)
          .map((s) => RouteStep(
                instruction: _cleanInstruction(
                  s['maneuver']?['type']?.toString() ?? '',
                  s['name']?.toString() ?? '',
                ),
                distanceMeters: (s['distance'] as num).toDouble(),
              ))
          .where((s) => s.instruction.isNotEmpty)
          .toList();

      return RouteResult(
        points: coords,
        distanceMeters: distance,
        durationSeconds: duration,
        steps: steps,
      );
    } catch (_) {
      return null;
    }
  }

  static String _cleanInstruction(String type, String name) {
    final street = name.isEmpty ? '' : ' on $name';
    switch (type) {
      case 'depart':
        return 'Start$street';
      case 'arrive':
        return 'Arrive at destination';
      case 'turn':
        return 'Turn$street';
      case 'merge':
        return 'Merge$street';
      case 'roundabout':
        return 'Enter roundabout$street';
      case 'exit roundabout':
        return 'Exit roundabout$street';
      case 'new name':
        return 'Continue$street';
      case 'notification':
        return 'Note$street';
      default:
        return type.isNotEmpty ? '${_capitalize(type)}$street' : '';
    }
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    return '${meters.round()} m';
  }

  static String formatDuration(double seconds) {
    final mins = (seconds / 60).round();
    if (mins >= 60) {
      final h = mins ~/ 60;
      final m = mins % 60;
      return '${h}h ${m}min';
    }
    return '${mins}min';
  }
}

class RouteResult {
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
  final List<RouteStep> steps;

  RouteResult({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.steps,
  });
}

class RouteStep {
  final String instruction;
  final double distanceMeters;

  RouteStep({required this.instruction, required this.distanceMeters});
}
