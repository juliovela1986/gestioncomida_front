import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Ayuda reutilizable: Nombre único vs Tipo (SCRUM-210).
Future<void> showLocationHelpDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.translate('location_help_title')),
      content: SingleChildScrollView(
        child: Text(l10n.translate('location_help_body')),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.translate('beta_notice_dismiss')),
        ),
      ],
    ),
  );
}
