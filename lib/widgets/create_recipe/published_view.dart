import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// S5 success view, shown after a recipe is published.
class PublishedView extends StatelessWidget {
  const PublishedView({
    super.key,
    required this.title,
    required this.onViewRecipe,
    required this.onCreateAnother,
  });

  final String title;
  final VoidCallback onViewRecipe;
  final VoidCallback onCreateAnother;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(l10n.createPublished, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l10n.createPublishedBody(title), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onViewRecipe,
              child: Text(l10n.createViewRecipe),
            ),
            TextButton(
              onPressed: onCreateAnother,
              child: Text(l10n.createAnother),
            ),
          ],
        ),
      ),
    );
  }
}
