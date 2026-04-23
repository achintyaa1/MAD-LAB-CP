import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Using Open-Meteo (free, no API key needed)
  static const String _base = 'https://api.open-meteo.com/v1/forecast';

  static Future<WeatherData?> getWeather(double lat, double lng) async {
    final url = Uri.parse(
      '$_base?latitude=$lat&longitude=$lng'
      '&current=temperature_2m,weathercode,windspeed_10m'
      '&temperature_unit=celsius',
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final current = data['current'];
        final code = current['weathercode'] as int;
        return WeatherData(
          temp: (current['temperature_2m'] as num).toDouble(),
          description: _descriptionFromCode(code),
          icon: _iconFromCode(code),
          windSpeed: (current['windspeed_10m'] as num).toDouble(),
        );
      }
    } catch (_) {}
    return null;
  }

  static String _descriptionFromCode(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 9) return 'Foggy';
    if (code <= 19) return 'Drizzle';
    if (code <= 29) return 'Rain';
    if (code <= 39) return 'Snow';
    if (code <= 49) return 'Fog';
    if (code <= 59) return 'Drizzle';
    if (code <= 69) return 'Rain';
    if (code <= 79) return 'Snow';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static String _iconFromCode(int code) {
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 9) return '🌫️';
    if (code <= 39) return '🌧️';
    if (code <= 49) return '🌫️';
    if (code <= 69) return '🌧️';
    if (code <= 79) return '❄️';
    if (code <= 99) return '⛈️';
    return '🌡️';
  }
}

class WeatherData {
  final double temp;
  final String description;
  final String icon;
  final double windSpeed;

  WeatherData({
    required this.temp,
    required this.description,
    required this.icon,
    required this.windSpeed,
  });
}
