import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// FAQ corta rejugable (SCRUM-203).
class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topics = <({String titleKey, String bodyKey})>[
      (titleKey: 'faq_ticket_title', bodyKey: 'faq_ticket_body'),
      (titleKey: 'location_help_title', bodyKey: 'location_help_body'),
      (titleKey: 'faq_expiry_title', bodyKey: 'faq_expiry_body'),
      (titleKey: 'faq_shopping_title', bodyKey: 'faq_shopping_body'),
    ];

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
          ...topics.map(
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
