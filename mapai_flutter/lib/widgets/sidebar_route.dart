import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../services/geocoding_service.dart';
import '../services/routing_service.dart';
import '../theme/app_theme.dart';

class SidebarRoute extends StatefulWidget {
  const SidebarRoute({super.key});

  @override
  State<SidebarRoute> createState() => _SidebarRouteState();
}

class _SidebarRouteState extends State<SidebarRoute> {
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  bool _expanded = true;

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  Future<void> _getRoute() async {
    final provider = context.read<MapProvider>();

    // Geocode if not set
    if (provider.routeFrom == null && _fromCtrl.text.isNotEmpty) {
      final results = await GeocodingService.search(_fromCtrl.text);
      if (results.isNotEmpty) {
        provider.setRouteFrom(
            LatLng(results[0].lat, results[0].lng), results[0].shortName);
      }
    }
    if (provider.routeTo == null && _toCtrl.text.isNotEmpty) {
      final results = await GeocodingService.search(_toCtrl.text);
      if (results.isNotEmpty) {
        provider.setRouteTo(
            LatLng(results[0].lat, results[0].lng), results[0].shortName);
      }
    }
    await provider.getRoute();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    return _SectionCard(
      icon: Icons.route_rounded,
      title: 'Route Planner',
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      child: Column(
        children: [
          // From
          _RouteField(
            controller: _fromCtrl,
            hint: 'Starting point...',
            dotColor: AppTheme.accentGreen,
            onChanged: (v) {
              if (v.isEmpty) provider.setRouteFrom(
                  const LatLng(0, 0), '');
            },
            onSubmit: (_) => _getRoute(),
          ),
          _ConnectorLine(),
          // To
          _RouteField(
            controller: _toCtrl,
            hint: 'Destination...',
            dotColor: AppTheme.accentOrange,
            onChanged: (v) {
              if (v.isEmpty) provider.setRouteTo(
                  const LatLng(0, 0), '');
            },
            onSubmit: (_) => _getRoute(),
          ),
          const SizedBox(height: 12),

          // Transport modes
          Row(
            children: [
              _ModeButton(
                  icon: Icons.directions_car_rounded,
                  mode: 'car',
                  label: 'Drive'),
              const SizedBox(width: 8),
              _ModeButton(
                  icon: Icons.directions_bike_rounded,
                  mode: 'bike',
                  label: 'Bike'),
              const SizedBox(width: 8),
              _ModeButton(
                  icon: Icons.directions_walk_rounded,
                  mode: 'walk',
                  label: 'Walk'),
            ],
          ),
          const SizedBox(height: 12),

          // Get Route button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: provider.isRoutingLoading ? null : _getRoute,
              icon: provider.isRoutingLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.navigation_rounded, size: 18),
              label: Text(provider.isRoutingLoading ? 'Calculating...' : 'Get Route'),
            ),
          ),

          // Route info
          if (provider.currentRoute != null) ...[
            const SizedBox(height: 12),
            _RouteInfoCard(route: provider.currentRoute!),
          ],

          // Clear route
          if (provider.currentRoute != null || provider.routeFrom != null)
            TextButton.icon(
              onPressed: () {
                provider.clearRoute();
                _fromCtrl.clear();
                _toCtrl.clear();
              },
              icon: const Icon(Icons.clear_rounded, size: 16),
              label: const Text('Clear Route'),
              style: TextButton.styleFrom(foregroundColor: AppTheme.textMuted),
            ),
        ],
      ),
    );
  }
}

class _RouteField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Color dotColor;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmit;

  const _RouteField({
    required this.controller,
    required this.hint,
    required this.dotColor,
    required this.onChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration:
              BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmit,
            style: const TextStyle(color: AppTheme.text, fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectorLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 4),
        Container(
          width: 2,
          height: 20,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.border,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String mode;
  final String label;

  const _ModeButton(
      {required this.icon, required this.mode, required this.label});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    final isActive = provider.routeMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<MapProvider>().setRouteMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.primary.withOpacity(0.15)
                : AppTheme.bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? AppTheme.primary : AppTheme.border,
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: isActive ? AppTheme.primary : AppTheme.textMuted,
                  size: 18),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color:
                          isActive ? AppTheme.primary : AppTheme.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteInfoCard extends StatelessWidget {
  final RouteResult route;
  const _RouteInfoCard({required this.route});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded,
                  color: AppTheme.primary, size: 16),
              const SizedBox(width: 6),
              Text(
                '${RoutingService.formatDistance(route.distanceMeters)}  •  ${RoutingService.formatDuration(route.durationSeconds)}',
                style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13),
              ),
            ],
          ),
          if (route.steps.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(color: AppTheme.border, height: 1),
            const SizedBox(height: 8),
            ...route.steps.take(5).map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.arrow_right_rounded,
                            color: AppTheme.textMuted, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${step.instruction} (${RoutingService.formatDistance(step.distanceMeters)})',
                            style: const TextStyle(
                                fontSize: 11, color: AppTheme.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (route.steps.length > 5)
              Text(
                '+${route.steps.length - 5} more steps',
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textFaint),
              ),
          ],
        ],
      ),
    );
  }
}

// ─── Shared section card widget ───────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final Widget? badge;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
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
            onTap: onToggle,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.text)),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    badge!,
                  ],
                  const Spacer(),
                  Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textMuted,
                      size: 20),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const Divider(height: 1, color: AppTheme.border),
            Padding(
              padding: const EdgeInsets.all(14),
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}
