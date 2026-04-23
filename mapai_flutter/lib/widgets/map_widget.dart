import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class MapWidget extends StatefulWidget {
  const MapWidget({super.key});

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  String _tileUrl(MapLayer layer) {
    switch (layer) {
      case MapLayer.satellite:
        return 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
      case MapLayer.dark:
        return 'https://tiles.stadiamaps.com/tiles/alidade_smooth_dark/{z}/{x}/{y}{r}.png';
      case MapLayer.terrain:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
      case MapLayer.street:
      default:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();

    // Sync map controller to provider state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _mapController.move(provider.center, provider.zoom);
      } catch (_) {}
    });

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: provider.center,
        initialZoom: provider.zoom,
        onTap: (tapPos, latLng) {
          provider.onMapTap(latLng);
        },
        onMapEvent: (event) {
          // No-op: we drive the map programmatically
        },
      ),
      children: [
        // Tile Layer
        TileLayer(
          urlTemplate: _tileUrl(provider.layer),
          userAgentPackageName: 'com.mapai.mapai_app',
          maxZoom: 19,
        ),

        // Route polyline
        if (provider.currentRoute != null)
          PolylineLayer(
            polylines: [
              Polyline(
                points: provider.currentRoute!.points,
                color: AppTheme.primary,
                strokeWidth: 5.0,
                borderColor: AppTheme.primaryDark.withOpacity(0.5),
                borderStrokeWidth: 2,
              ),
            ],
          ),

        // Markers
        MarkerLayer(
          markers: [
            // User location
            if (provider.userLocation != null)
              Marker(
                point: provider.userLocation!,
                width: 40,
                height: 40,
                child: _UserLocationMarker(),
              ),

            // Selected location
            if (provider.selectedLocation != null)
              Marker(
                point: provider.selectedLocation!,
                width: 40,
                height: 56,
                child: _PinMarker(color: AppTheme.accentOrange),
              ),

            // Route from
            if (provider.routeFrom != null)
              Marker(
                point: provider.routeFrom!,
                width: 36,
                height: 50,
                child: _PinMarker(color: AppTheme.accentGreen),
              ),

            // Route to
            if (provider.routeTo != null)
              Marker(
                point: provider.routeTo!,
                width: 36,
                height: 50,
                child: _PinMarker(color: AppTheme.accentOrange),
              ),

            // Saved places
            ...provider.savedPlaces.map(
              (place) => Marker(
                point: LatLng(place.lat, place.lng),
                width: 32,
                height: 44,
                child: _PinMarker(color: AppTheme.accent),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UserLocationMarker extends StatefulWidget {
  @override
  State<_UserLocationMarker> createState() => _UserLocationMarkerState();
}

class _UserLocationMarkerState extends State<_UserLocationMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 40 * _animation.value,
            height: 40 * _animation.value,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary.withOpacity(0.2 * _animation.value),
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PinMarker extends StatelessWidget {
  final Color color;
  const _PinMarker({required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 2)
            ],
          ),
          child: const Icon(Icons.location_on, color: Colors.white, size: 16),
        ),
        Container(
          width: 2,
          height: 12,
          color: color,
        ),
      ],
    );
  }
}
