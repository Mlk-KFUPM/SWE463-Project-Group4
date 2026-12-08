import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../models/recipe.dart';
import '../../utils/content_direction.dart';

/// S5 preview: a read-only view of the recipe before it is published.
class RecipePreview extends StatelessWidget {
  const RecipePreview({super.key, required this.recipe});

  final Recipe recipe;

  // Shows 3.0 as "3" and 0.5 as "0.5".
  String _quantity(double value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  // A broken link shows an icon instead of an error.
  Widget _photo(BuildContext context, String link) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8, bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.network(
            link,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        if (recipe.coverImageUrl != null)
          _photo(context, recipe.coverImageUrl!),
        Text(
          recipe.title,
          style: theme.textTheme.headlineSmall,
          textDirection: contentDirection(recipe.title),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.createSummary(
            recipe.category.label(context),
            recipe.prepTimeMinutes,
            recipe.difficulty.label(context),
            recipe.servings,
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.createStepIngredients, style: theme.textTheme.titleMedium),
        for (final ingredient in recipe.ingredients)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
            child: Text(
              '${_quantity(ingredient.quantity)} ${ingredient.unit}  '
              '${ingredient.name}',
              textDirection: contentDirection(
                '${ingredient.unit} ${ingredient.name}',
              ),
            ),
          ),
        const Divider(height: 32),
        Text(l10n.createStepSteps, style: theme.textTheme.titleMedium),
        for (var i = 0; i < recipe.steps.length; i++)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(radius: 12, child: Text('${i + 1}')),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.steps[i].text,
                        textDirection: contentDirection(recipe.steps[i].text),
                      ),
                      if (recipe.steps[i].photoUrl != null)
                        _photo(context, recipe.steps[i].photoUrl!),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
