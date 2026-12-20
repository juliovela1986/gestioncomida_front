import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class _IntroPage {
  const _IntroPage({
    required this.icon,
    required this.color,
    required this.titleKey,
    required this.bodyKey,
  });

  final IconData icon;
  final Color color;
  final String titleKey;
  final String bodyKey;
}

/// Intro rejugable estilo «conoce la app en pocos pasos» (SCRUM-195 / 184).
class AppIntroScreen extends StatefulWidget {
  const AppIntroScreen({super.key, this.onFinished});

  /// Si es null, solo hace pop (reabrir desde Más).
  final VoidCallback? onFinished;

  @override
  State<AppIntroScreen> createState() => _AppIntroScreenState();
}

class _AppIntroScreenState extends State<AppIntroScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  static const List<_IntroPage> _pages = [
    _IntroPage(
      icon: Icons.waving_hand_outlined,
      color: Colors.teal,
      titleKey: 'intro_welcome_title',
      bodyKey: 'intro_welcome_body',
    ),
    _IntroPage(
      icon: Icons.receipt_long_outlined,
      color: Colors.deepOrange,
      titleKey: 'intro_ticket_title',
      bodyKey: 'intro_ticket_body',
    ),
    _IntroPage(
      icon: Icons.kitchen_outlined,
      color: Colors.indigo,
      titleKey: 'intro_inventory_title',
      bodyKey: 'intro_inventory_body',
    ),
    _IntroPage(
      icon: Icons.event_available_outlined,
      color: Color(0xFFF9A825),
      titleKey: 'intro_expiry_title',
      bodyKey: 'intro_expiry_body',
    ),
    _IntroPage(
      icon: Icons.shopping_cart_outlined,
      color: Colors.green,
      titleKey: 'intro_shopping_title',
      bodyKey: 'intro_shopping_body',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _next() {
    if (_index >= _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLast = _index == _pages.length - 1;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(l10n.translate('intro_skip')),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final page = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: page.color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(page.icon, size: 56, color: page.color),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          l10n.translate(page.titleKey),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.translate(page.bodyKey),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.45,
                            color: theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 18 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? theme.colorScheme.primary
                        : theme.colorScheme.primary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(
                    isLast
                        ? l10n.translate('intro_done')
                        : l10n.translate('intro_next'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
