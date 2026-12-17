import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

class _FaqTopic {
  const _FaqTopic(this.titleKey, this.bodyKey);

  final String titleKey;
  final String bodyKey;
}

/// FAQ corta rejugable (SCRUM-203).
class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key});

  static const List<_FaqTopic> _topics = [
    _FaqTopic('faq_ticket_title', 'faq_ticket_body'),
    _FaqTopic('location_help_title', 'location_help_body'),
    _FaqTopic('faq_expiry_title', 'faq_expiry_body'),
    _FaqTopic('faq_shopping_title', 'faq_shopping_body'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('help_faq_title'))),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Text(
              l10n.translate('help_faq_intro'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          ..._topics.map(
            (t) => ExpansionTile(
              title: Text(l10n.translate(t.titleKey)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.translate(t.bodyKey)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
