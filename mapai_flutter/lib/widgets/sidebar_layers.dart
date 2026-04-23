import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class SidebarLayers extends StatefulWidget {
  const SidebarLayers({super.key});

  @override
  State<SidebarLayers> createState() => _SidebarLayersState();
}

class _SidebarLayersState extends State<SidebarLayers> {
  bool _expanded = true;

  static const _layers = [
    (MapLayer.street, Icons.signpost_rounded, 'Street'),
    (MapLayer.satellite, Icons.satellite_alt_rounded, 'Satellite'),
    (MapLayer.dark, Icons.dark_mode_rounded, 'Dark'),
    (MapLayer.terrain, Icons.landscape_rounded, 'Terrain'),
  ];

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
                  const Icon(Icons.layers_rounded,
                      color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  const Text('Map Layers',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.text)),
                  const Spacer(),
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
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: _layers.map((l) {
                  final isActive = provider.layer == l.$1;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GestureDetector(
                        onTap: () =>
                            context.read<MapProvider>().setLayer(l.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppTheme.primary.withOpacity(0.15)
                                : AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isActive
                                  ? AppTheme.primary
                                  : AppTheme.border,
                              width: isActive ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(l.$2,
                                  color: isActive
                                      ? AppTheme.primary
                                      : AppTheme.textMuted,
                                  size: 18),
                              const SizedBox(height: 4),
                              Text(l.$3,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: isActive
                                          ? AppTheme.primary
                                          : AppTheme.textMuted,
                                      fontWeight: isActive
                                          ? FontWeight.w600
                                          : FontWeight.normal)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
