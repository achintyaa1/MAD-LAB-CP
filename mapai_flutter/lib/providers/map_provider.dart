import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/saved_place.dart';
import '../models/search_result.dart';
import '../services/geocoding_service.dart';
import '../services/routing_service.dart';
import '../services/weather_service.dart';

enum MapLayer { street, satellite, dark, terrain }

class MapProvider extends ChangeNotifier {
  // Map state
  LatLng _center = const LatLng(20.5937, 78.9629); // India center
  double _zoom = 5.0;
  MapLayer _layer = MapLayer.street;
  LatLng? _userLocation;
  LatLng? _selectedLocation;
  String _selectedLocationName = '';

  // Search
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;

  // Route
  RouteResult? _currentRoute;
  bool _isRoutingLoading = false;
  String _routeMode = 'car';
  LatLng? _routeFrom;
  LatLng? _routeTo;
  String _routeFromName = '';
  String _routeToName = '';

  // Weather
  WeatherData? _weather;

  // Saved places
  List<SavedPlace> _savedPlaces = [];

  // AI
  List<ChatMessage> _chatMessages = [
    ChatMessage(
      isBot: true,
      text: "Hey! I'm your AI map assistant. Ask me about places, routes, or what's nearby! 🗺️",
    ),
  ];
  bool _isAiThinking = false;

  // Sidebar
  bool _sidebarOpen = true;

  // Getters
  LatLng get center => _center;
  double get zoom => _zoom;
  MapLayer get layer => _layer;
  LatLng? get userLocation => _userLocation;
  LatLng? get selectedLocation => _selectedLocation;
  String get selectedLocationName => _selectedLocationName;
  List<SearchResult> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  RouteResult? get currentRoute => _currentRoute;
  bool get isRoutingLoading => _isRoutingLoading;
  String get routeMode => _routeMode;
  LatLng? get routeFrom => _routeFrom;
  LatLng? get routeTo => _routeTo;
  String get routeFromName => _routeFromName;
  String get routeToName => _routeToName;
  WeatherData? get weather => _weather;
  List<SavedPlace> get savedPlaces => _savedPlaces;
  List<ChatMessage> get chatMessages => _chatMessages;
  bool get isAiThinking => _isAiThinking;
  bool get sidebarOpen => _sidebarOpen;

  MapProvider() {
    _loadSavedPlaces();
    _fetchUserLocation();
  }

  // ── Location ──────────────────────────────────────────────────────────────

  Future<void> _fetchUserLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) return;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _userLocation = LatLng(pos.latitude, pos.longitude);
      _center = _userLocation!;
      _zoom = 13.0;
      notifyListeners();
      _fetchWeather(pos.latitude, pos.longitude);
    } catch (_) {}
  }

  Future<void> locateMe() async {
    await _fetchUserLocation();
    if (_userLocation != null) {
      _center = _userLocation!;
      _zoom = 15.0;
      notifyListeners();
    }
  }

  // ── Weather ───────────────────────────────────────────────────────────────

  Future<void> _fetchWeather(double lat, double lng) async {
    final data = await WeatherService.getWeather(lat, lng);
    if (data != null) {
      _weather = data;
      notifyListeners();
    }
  }

  void updateWeatherForLocation(LatLng loc) {
    _fetchWeather(loc.latitude, loc.longitude);
  }

  // ── Map Layer ─────────────────────────────────────────────────────────────

  void setLayer(MapLayer layer) {
    _layer = layer;
    notifyListeners();
  }

  // ── Center / Zoom ─────────────────────────────────────────────────────────

  void setCenter(LatLng center, {double? zoom}) {
    _center = center;
    if (zoom != null) _zoom = zoom;
    notifyListeners();
  }

  void zoomIn() {
    _zoom = (_zoom + 1).clamp(2.0, 19.0);
    notifyListeners();
  }

  void zoomOut() {
    _zoom = (_zoom - 1).clamp(2.0, 19.0);
    notifyListeners();
  }

  // ── Search ────────────────────────────────────────────────────────────────

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    _isSearching = true;
    notifyListeners();
    _searchResults = await GeocodingService.search(query);
    _isSearching = false;
    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void selectSearchResult(SearchResult result) {
    _center = LatLng(result.lat, result.lng);
    _zoom = 15.0;
    _selectedLocation = LatLng(result.lat, result.lng);
    _selectedLocationName = result.displayName;
    _searchResults = [];
    notifyListeners();
    _fetchWeather(result.lat, result.lng);
  }

  // ── Location tap (from map) ───────────────────────────────────────────────

  Future<void> onMapTap(LatLng loc) async {
    _selectedLocation = loc;
    notifyListeners();
    final name = await GeocodingService.reverse(loc.latitude, loc.longitude);
    _selectedLocationName = name;
    notifyListeners();
  }

  void clearSelectedLocation() {
    _selectedLocation = null;
    _selectedLocationName = '';
    notifyListeners();
  }

  // ── Routing ───────────────────────────────────────────────────────────────

  void setRouteMode(String mode) {
    _routeMode = mode;
    notifyListeners();
  }

  void setRouteFrom(LatLng loc, String name) {
    _routeFrom = loc;
    _routeFromName = name;
    notifyListeners();
  }

  void setRouteTo(LatLng loc, String name) {
    _routeTo = loc;
    _routeToName = name;
    notifyListeners();
  }

  Future<void> getRoute() async {
    if (_routeFrom == null || _routeTo == null) return;
    _isRoutingLoading = true;
    _currentRoute = null;
    notifyListeners();
    final result = await RoutingService.getRoute(
      from: _routeFrom!,
      to: _routeTo!,
      mode: _routeMode,
    );
    _currentRoute = result;
    _isRoutingLoading = false;
    if (result != null && result.points.isNotEmpty) {
      // Fit map to route bounds
      final lats = result.points.map((p) => p.latitude);
      final lngs = result.points.map((p) => p.longitude);
      final centerLat = (lats.reduce((a, b) => a + b)) / lats.length;
      final centerLng = (lngs.reduce((a, b) => a + b)) / lngs.length;
      _center = LatLng(centerLat, centerLng);
      _zoom = 12.0;
    }
    notifyListeners();
  }

  void clearRoute() {
    _currentRoute = null;
    _routeFrom = null;
    _routeTo = null;
    _routeFromName = '';
    _routeToName = '';
    notifyListeners();
  }

  // ── Saved Places ──────────────────────────────────────────────────────────

  Future<void> _loadSavedPlaces() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('saved_places') ?? [];
    _savedPlaces = raw.map((s) => SavedPlace.fromJson(s)).toList();
    notifyListeners();
  }

  Future<void> savePlace(SavedPlace place) async {
    _savedPlaces.add(place);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'saved_places', _savedPlaces.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  Future<void> removePlace(String id) async {
    _savedPlaces.removeWhere((p) => p.id == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'saved_places', _savedPlaces.map((p) => p.toJson()).toList());
    notifyListeners();
  }

  bool isPlaceSaved(double lat, double lng) {
    return _savedPlaces.any(
        (p) => (p.lat - lat).abs() < 0.0001 && (p.lng - lng).abs() < 0.0001);
  }

  // ── AI ────────────────────────────────────────────────────────────────────

  Future<void> sendAiMessage(String text) async {
    if (text.trim().isEmpty) return;
    _chatMessages.add(ChatMessage(isBot: false, text: text));
    _isAiThinking = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    // Import here to avoid circular dep
    final locationName = _selectedLocationName.isNotEmpty
        ? _selectedLocationName.split(',')[0]
        : 'your area';

    final response = await _callAi(text, locationName);
    _chatMessages.add(ChatMessage(isBot: true, text: response));
    _isAiThinking = false;
    notifyListeners();
  }

  Future<String> _callAi(String question, String locationName) async {
    // Lazy import to avoid top-level circular refs
    final q = question.toLowerCase();
    final loc = _userLocation ?? _center;

    if (q.contains('restaurant') || q.contains('food') || q.contains('eat')) {
      return '🍽️ To find restaurants near **$locationName**, search "restaurant" in the search bar above! OpenStreetMap has extensive food listings in your area (${loc.latitude.toStringAsFixed(3)}, ${loc.longitude.toStringAsFixed(3)}).';
    } else if (q.contains('hospital') || q.contains('medical')) {
      return '🏥 For hospitals near **$locationName**, search "hospital" in the search bar. Emergency? Call your local emergency number immediately!';
    } else if (q.contains('coffee') || q.contains('cafe')) {
      return '☕ Coffee shops near **$locationName** can be found by searching "cafe" or "coffee" in the search bar!';
    } else if (q.contains('hotel') || q.contains('stay')) {
      return '🏨 To find hotels near **$locationName**, search "hotel" or "accommodation" in the search bar!';
    } else if (q.contains('attraction') || q.contains('tourist')) {
      return '🏛️ Popular attractions near **$locationName**: Search for "museum", "park", "temple", or "monument" to discover places to visit!';
    } else if (q.contains('route') || q.contains('direction')) {
      return '🗺️ Use the **Route Planner** panel! Enter start and end, pick transport mode (🚗 Car / 🚲 Bike / 🚶 Walk), then tap "Get Route".';
    } else if (q.contains('weather')) {
      final w = _weather;
      if (w != null) {
        return '${w.icon} Current weather near **$locationName**:\n• Temperature: ${w.temp.toStringAsFixed(1)}°C\n• Condition: ${w.description}\n• Wind: ${w.windSpeed.toStringAsFixed(1)} km/h';
      }
      return '🌤️ Weather info is shown in the top-right widget on the map!';
    } else if (q.contains('save') || q.contains('bookmark')) {
      return '📌 Tap anywhere on the map → select the location → tap the ⭐ save button in the popup panel!';
    }
    return '🤖 I can help you explore **$locationName**! Try asking about:\n• Nearby restaurants, hospitals, or hotels\n• Getting directions somewhere\n• Current weather conditions\n• How to save favorite places';
  }

  // ── Sidebar ───────────────────────────────────────────────────────────────

  void toggleSidebar() {
    _sidebarOpen = !_sidebarOpen;
    notifyListeners();
  }
}

class ChatMessage {
  final bool isBot;
  final String text;
  final DateTime time;

  ChatMessage({
    required this.isBot,
    required this.text,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}
