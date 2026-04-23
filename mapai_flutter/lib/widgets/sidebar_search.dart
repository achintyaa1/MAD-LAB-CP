import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class SidebarSearch extends StatefulWidget {
  const SidebarSearch({super.key});

  @override
  State<SidebarSearch> createState() => _SidebarSearchState();
}

class _SidebarSearchState extends State<SidebarSearch> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<MapProvider>().search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MapProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          // Search field
          Container(
            decoration: BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 14),
                  child:
                      Icon(Icons.search_rounded, color: AppTheme.textMuted, size: 20),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: _onChanged,
                    style: const TextStyle(color: AppTheme.text, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search places, addresses...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ),
                if (_controller.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppTheme.textMuted, size: 18),
                    onPressed: () {
                      _controller.clear();
                      provider.clearSearch();
                    },
                  ),
              ],
            ),
          ),

          // Results
          if (provider.isSearching)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.primary),
            )
          else if (provider.searchResults.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: AppTheme.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.searchResults.length,
                separatorBuilder: (_, __) => const Divider(
                    height: 1, color: AppTheme.border, indent: 16),
                itemBuilder: (_, i) {
                  final r = provider.searchResults[i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_rounded,
                        color: AppTheme.primary, size: 18),
                    title: Text(r.shortName,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.text)),
                    subtitle: Text(
                      r.displayName.length > 50
                          ? '${r.displayName.substring(0, 50)}...'
                          : r.displayName,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textMuted),
                    ),
                    onTap: () {
                      provider.selectSearchResult(r);
                      _controller.text = r.shortName;
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
