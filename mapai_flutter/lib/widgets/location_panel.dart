import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/saved_place.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class LocationPanel extends StatelessWidget {
  const LocationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    final loc = provider.selectedLocation;
    if (loc == null) return const SizedBox.shrink();

    final name = provider.selectedLocationName;
    final shortName = name.isNotEmpty
        ? (name.split(',').first.trim())
        : '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}';
    final isSaved = provider.isPlaceSaved(loc.latitude, loc.longitude);

    return Positioned(
      bottom: 24,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.place_rounded,
                        color: AppTheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shortName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.text),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        if (name.isNotEmpty)
                          Text(
                            name.length > 60
                                ? '${name.substring(0, 60)}...'
                                : name,
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textMuted),
                            maxLines: 2,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppTheme.textMuted, size: 20),
                    onPressed: () => provider.clearSelectedLocation(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textFaint,
                    fontFamily: 'monospace'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        provider.setRouteFrom(loc, shortName);
                        provider.clearSelectedLocation();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Set as route start'),
                            backgroundColor: AppTheme.accentGreen,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.my_location_rounded, size: 14),
                      label: const Text('From here', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentGreen,
                        side: BorderSide(
                            color: AppTheme.accentGreen.withOpacity(0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        provider.setRouteTo(loc, shortName);
                        provider.clearSelectedLocation();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Set as route destination'),
                            backgroundColor: AppTheme.accentOrange,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.flag_rounded, size: 14),
                      label: const Text('Go here', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentOrange,
                        side: BorderSide(
                            color: AppTheme.accentOrange.withOpacity(0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Save/unsave button
                  GestureDetector(
                    onTap: () {
                      if (isSaved) {
                        final place = provider.savedPlaces.firstWhere(
                          (p) =>
                              (p.lat - loc.latitude).abs() < 0.0001 &&
                              (p.lng - loc.longitude).abs() < 0.0001,
                        );
                        provider.removePlace(place.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Place removed from saved'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } else {
                        provider.savePlace(SavedPlace(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: shortName,
                          address: name,
                          lat: loc.latitude,
                          lng: loc.longitude,
                          savedAt: DateTime.now(),
                        ));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('📌 Place saved!'),
                            backgroundColor: AppTheme.accent,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSaved
                            ? AppTheme.accent.withOpacity(0.15)
                            : AppTheme.bgCardHover,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSaved
                              ? AppTheme.accent.withOpacity(0.4)
                              : AppTheme.border,
                        ),
                      ),
                      child: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color:
                            isSaved ? AppTheme.accent : AppTheme.textMuted,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
