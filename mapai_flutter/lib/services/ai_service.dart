import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  // Using wttr.in style contextual responses + Wikipedia snippets
  // For a real AI, replace with Gemini/OpenAI API key

  static Future<String> ask({
    required String question,
    required double lat,
    required double lng,
    required String locationName,
  }) async {
    // Simulate smart AI responses based on query type
    final q = question.toLowerCase();

    if (q.contains('restaurant') || q.contains('food') || q.contains('eat')) {
      return _nearbyResponse('restaurants', locationName, lat, lng);
    } else if (q.contains('hospital') || q.contains('medical') || q.contains('doctor')) {
      return _nearbyResponse('hospitals', locationName, lat, lng);
    } else if (q.contains('coffee') || q.contains('cafe')) {
      return _nearbyResponse('coffee shops', locationName, lat, lng);
    } else if (q.contains('hotel') || q.contains('stay') || q.contains('accommodation')) {
      return _nearbyResponse('hotels', locationName, lat, lng);
    } else if (q.contains('attraction') || q.contains('tourist') || q.contains('visit')) {
      return _nearbyResponse('tourist attractions', locationName, lat, lng);
    } else if (q.contains('weather')) {
      return '🌤️ Weather info is shown in the widget on the map. It updates when you move to a new location!';
    } else if (q.contains('route') || q.contains('direction') || q.contains('navigate')) {
      return '🗺️ Use the **Route Planner** section! Enter your start and destination, pick your transport mode (car/bike/walk), then tap "Get Route".';
    } else if (q.contains('save') || q.contains('bookmark')) {
      return '📌 Long-press any location on the map to get options, or tap a location and use the save button in the popup!';
    } else if (q.contains('layer') || q.contains('satellite') || q.contains('dark')) {
      return '🗂️ Use the **Map Layers** section in the sidebar to switch between Street, Satellite, Dark Mode, and Terrain views!';
    } else if (q.contains('location') || q.contains('where am i')) {
      return '📍 Your current location is near **$locationName** (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}). Tap the crosshair button to center the map on you.';
    } else {
      return await _wikiSnippet(question, locationName);
    }
  }

  static String _nearbyResponse(String type, String location, double lat, double lng) {
    final osmUrl = 'https://www.openstreetmap.org/#map=15/${lat.toStringAsFixed(4)}/${lng.toStringAsFixed(4)}';
    return '🔍 To find **$type** near **$location**, you can:\n\n'
        '1. Use the search bar above and type the type of place\n'
        '2. The map will show results from OpenStreetMap\n'
        '3. Tap any result to see details and get directions\n\n'
        'You\'re currently at: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  static Future<String> _wikiSnippet(String query, String location) async {
    try {
      final uri = Uri.parse(
          'https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(query)}');
      final resp = await http.get(uri).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        final extract = data['extract'] as String? ?? '';
        if (extract.isNotEmpty) {
          final short = extract.length > 300 ? '${extract.substring(0, 300)}...' : extract;
          return '📚 Here\'s what I found:\n\n$short';
        }
      }
    } catch (_) {}
    return '🤖 I can help you with:\n\n'
        '• Finding nearby restaurants, hospitals, hotels\n'
        '• Getting directions between places\n'
        '• Switching map layers (satellite, dark, terrain)\n'
        '• Saving favorite locations\n'
        '• Weather information\n\n'
        'Try asking something specific about your current location near **$location**!';
  }
}
