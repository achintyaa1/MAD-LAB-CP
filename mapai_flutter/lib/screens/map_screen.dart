import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/map_widget.dart';
import '../widgets/sidebar.dart';
import '../widgets/location_panel.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Row(
        children: [
          // Sidebar
          const Sidebar(),

          // Map area
          Expanded(
            child: Stack(
              children: [
                // Map
                const MapWidget(),

                // Top controls bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _TopBar(),
                ),

                // FAB controls (right side)
                Positioned(
                  right: 12,
                  bottom: 120,
                  child: _FabControls(),
                ),

                // Weather widget (top right)
                Positioned(
                  top: 64,
                  right: 12,
                  child: _WeatherWidget(),
                ),

                // Coordinates display (bottom left)
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: _CoordsDisplay(),
                ),

                // Location info panel (bottom center)
                if (provider.selectedLocation != null)
                  const LocationPanel(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 12,
        right: 12,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.bg.withOpacity(0.95),
            AppTheme.bg.withOpacity(0.0),
          ],
        ),
      ),
      child: Row(
        children: [
          // Sidebar toggle
          GestureDetector(
            onTap: () => context.read<MapProvider>().toggleSidebar(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.menu_rounded,
                  color: AppTheme.textMuted, size: 20),
            ),
          ),
          const SizedBox(width: 12),

          // Live traffic badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                _PulseDot(),
                const SizedBox(width: 6),
                const Text('Live Traffic',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.text,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.accentGreen
              .withOpacity(0.5 + 0.5 * _ctrl.value),
        ),
      ),
    );
  }
}

class _FabControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FabButton(
          icon: Icons.my_location_rounded,
          isPrimary: true,
          onTap: () => context.read<MapProvider>().locateMe(),
          tooltip: 'My Location',
        ),
        const SizedBox(height: 8),
        _FabButton(
          icon: Icons.add_rounded,
          onTap: () => context.read<MapProvider>().zoomIn(),
          tooltip: 'Zoom In',
        ),
        const SizedBox(height: 8),
        _FabButton(
          icon: Icons.remove_rounded,
          onTap: () => context.read<MapProvider>().zoomOut(),
          tooltip: 'Zoom Out',
        ),
      ],
    );
  }
}

class _FabButton extends StatelessWidget {
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;
  final String tooltip;

  const _FabButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isPrimary ? AppTheme.primary : AppTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isPrimary ? AppTheme.primary : AppTheme.border),
            boxShadow: [
              BoxShadow(
                color: (isPrimary ? AppTheme.primary : Colors.black)
                    .withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon,
              color: isPrimary ? Colors.white : AppTheme.textMuted, size: 20),
        ),
      ),
    );
  }
}

class _WeatherWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final weather = context.watch<MapProvider>().weather;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            weather?.icon ?? '🌡️',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                weather != null
                    ? '${weather.temp.toStringAsFixed(1)}°C'
                    : '--°C',
                style: const TextStyle(
                    color: AppTheme.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 14),
              ),
              Text(
                weather?.description ?? 'Loading...',
                style: const TextStyle(
                    color: AppTheme.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoordsDisplay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final loc = context.watch<MapProvider>().selectedLocation ??
        context.watch<MapProvider>().center;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.bgCard.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.gps_fixed, color: AppTheme.textFaint, size: 12),
          const SizedBox(width: 6),
          Text(
            '${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}',
            style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
                fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }
}
