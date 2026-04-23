import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import '../theme/app_theme.dart';

class SidebarAi extends StatefulWidget {
  const SidebarAi({super.key});

  @override
  State<SidebarAi> createState() => _SidebarAiState();
}

class _SidebarAiState extends State<SidebarAi> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _expanded = true;

  static const _quickPrompts = [
    ('🍽️ Restaurants', 'What are the best restaurants near me?'),
    ('🏛️ Attractions', 'Find me popular tourist attractions in this area'),
    ('🏥 Hospitals', 'What hospitals are nearby?'),
    ('☕ Coffee', 'Show me coffee shops around here'),
    ('🌤️ Weather', 'What is the weather like here?'),
    ('🗺️ Route help', 'How do I plan a route?'),
  ];

  void _send([String? override]) async {
    final text = override ?? _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    await context.read<MapProvider>().sendAiMessage(text);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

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
          // Header
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.smart_toy_rounded,
                      color: AppTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  const Text('AI Assistant',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppTheme.text)),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: const Text('BETA',
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.accent,
                            letterSpacing: 0.5)),
                  ),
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
              child: Column(
                children: [
                  // Chat window
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(10),
                      itemCount: provider.chatMessages.length +
                          (provider.isAiThinking ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == provider.chatMessages.length) {
                          return _ThinkingBubble();
                        }
                        final msg = provider.chatMessages[i];
                        return _ChatBubble(message: msg);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Quick prompts
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _quickPrompts.map((p) {
                      return GestureDetector(
                        onTap: () => _send(p.$2),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Text(p.$1,
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textMuted)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),

                  // Input row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          onSubmitted: (_) => _send(),
                          style: const TextStyle(
                              color: AppTheme.text, fontSize: 13),
                          decoration: const InputDecoration(
                            hintText: 'Ask AI about this map...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _send,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.primary, AppTheme.accent],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.send_rounded,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    return Padding(
      padding: EdgeInsets.only(
          left: isBot ? 0 : 32,
          right: isBot ? 32 : 0,
          bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isBot) ...[
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(right: 6, top: 2),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.accent],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.smart_toy_rounded,
                  color: Colors.white, size: 14),
            ),
          ],
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isBot
                    ? AppTheme.bgCardHover
                    : AppTheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isBot
                      ? AppTheme.border
                      : AppTheme.primary.withOpacity(0.3),
                ),
              ),
              child: Text(
                message.text,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.text, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThinkingBubble extends StatefulWidget {
  @override
  State<_ThinkingBubble> createState() => _ThinkingBubbleState();
}

class _ThinkingBubbleState extends State<_ThinkingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(right: 6, top: 2),
            decoration: BoxDecoration(
              gradient:
                  const LinearGradient(colors: [AppTheme.primary, AppTheme.accent]),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.smart_toy_rounded,
                color: Colors.white, size: 14),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.bgCardHover,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.border),
            ),
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (i) => Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(
                          0.3 + 0.7 * ((_ctrl.value + i * 0.3) % 1.0)),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
