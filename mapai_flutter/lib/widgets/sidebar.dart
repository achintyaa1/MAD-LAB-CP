import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';
import 'sidebar_search.dart';
import 'sidebar_route.dart';
import 'sidebar_ai.dart';
import 'sidebar_layers.dart';
import 'sidebar_saved.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final isOpen = context.watch<MapProvider>().sidebarOpen;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: isOpen ? 320 : 0,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: isOpen
          ? SizedBox(
              width: 320,
              child: Column(
                children: [
                  _SidebarHeader(),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: const [
                        SidebarSearch(),
                        SidebarRoute(),
                        SidebarAi(),
                        SidebarLayers(),
                        SidebarSaved(),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 52, 12, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                const Icon(Icons.map_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'MapAI',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: AppTheme.textMuted),
            onPressed: () => context.read<MapProvider>().toggleSidebar(),
          ),
        ],
      ),
    );
  }
}
