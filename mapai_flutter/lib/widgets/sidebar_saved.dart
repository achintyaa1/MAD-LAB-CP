import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../models/saved_place.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class SidebarSaved extends StatefulWidget {
  const SidebarSaved({super.key});

  @override
  State<SidebarSaved> createState() => _SidebarSavedState();
}

class _SidebarSavedState extends State<SidebarSaved> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      decoration: BoxDecoration(
        color: AppTheme.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.bookmark_rounded,
                      color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  const Text('Saved Places',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.text)),
                  const Spacer(),
                  if (provider.savedPlaces.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('${provider.savedPlaces.length}',
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w700)),
                    ),
                  const SizedBox(width: 6),
                  Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textMuted,
                      size: 20),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: AppTheme.border),
            if (provider.savedPlaces.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.bookmark_border_rounded,
                        color: AppTheme.textFaint, size: 32),
                    const SizedBox(height: 8),
                    const Text('No saved places yet.',
                        style: TextStyle(
                            color: AppTheme.textMuted, fontSize: 13)),
                    const SizedBox(height: 4),
                    const Text('Tap a location on the map to save it!',
                        style: TextStyle(
                            color: AppTheme.textFaint, fontSize: 11),
                        textAlign: TextAlign.center),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                itemCount: provider.savedPlaces.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: AppTheme.border),
                itemBuilder: (_, i) {
                  final place = provider.savedPlaces[i];
                  return ListTile(
                    dense: true,
                    leading: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.place_rounded,
                          color: AppTheme.accent, size: 16),
                    ),
                    title: Text(place.name,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.text)),
                    subtitle: Text(
                      place.address.length > 40
                          ? '${place.address.substring(0, 40)}...'
                          : place.address,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppTheme.textFaint, size: 18),
                      onPressed: () => provider.removePlace(place.id),
                    ),
                    onTap: () {
                      provider.setCenter(
                          LatLng(place.lat, place.lng),
                          zoom: 15);
                    },
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}
