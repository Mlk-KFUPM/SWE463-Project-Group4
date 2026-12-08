import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/labels.dart';
import '../../models/recipe.dart';
import 'validators.dart';

/// S5 step 1: title, cover photo link, category, prep time, servings and
/// difficulty.
/// The values live in CreateRecipeScreen, so Back and Next keep them.
class BasicInfoStep extends StatelessWidget {
  const BasicInfoStep({
    super.key,
    required this.title,
    required this.coverLink,
    required this.prepTime,
    required this.servings,
    required this.category,
    required this.difficulty,
    required this.onCategoryChanged,
    required this.onDifficultyChanged,
  });

  final TextEditingController title;
  final TextEditingController coverLink;
  final TextEditingController prepTime;
  final TextEditingController servings;
  final RecipeCategory? category;
  final Difficulty? difficulty;
  final ValueChanged<RecipeCategory?> onCategoryChanged;
  final ValueChanged<Difficulty> onDifficultyChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.all(16),
      children: [
        TextFormField(
          controller: title,
          decoration: InputDecoration(labelText: l10n.createRecipeTitle),
          validator: (value) => (value == null || value.trim().length < 3)
              ? l10n.createTitleTooShort
              : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: coverLink,
          decoration: InputDecoration(labelText: l10n.createCoverLink),
          keyboardType: TextInputType.url,
          validator: (value) => optionalImageLink(context, value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<RecipeCategory>(
          initialValue: category,
          decoration: InputDecoration(labelText: l10n.createCategory),
          items: [
            for (final c in RecipeCategory.values)
              DropdownMenuItem(value: c, child: Text(c.label(context))),
          ],
          onChanged: onCategoryChanged,
          validator: (value) =>
              value == null ? l10n.createChooseCategory : null,
        ),
        const SizedBox(height: 12),
        Row(
          // Top-aligned so both fields stay level when one shows an error.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: prepTime,
                decoration: InputDecoration(
                  labelText: l10n.createPrepTime,
                  errorMaxLines: 2,
                ),
                keyboardType: TextInputType.number,
                validator: (value) => positiveWholeNumber(context, value),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: servings,
                decoration: InputDecoration(
                  labelText: l10n.createServings,
                  errorMaxLines: 2,
                ),
                keyboardType: TextInputType.number,
                validator: (value) => positiveWholeNumber(context, value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // ChoiceChips are not a form field, so FormField gives them
        // validation and an error line like the other fields.
        FormField<Difficulty>(
          initialValue: difficulty,
          validator: (value) =>
              value == null ? l10n.createChooseDifficulty : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.createDifficulty, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final d in Difficulty.values)
                    ChoiceChip(
                      label: Text(d.label(context)),
                      selected: field.value == d,
                      onSelected: (_) {
                        field.didChange(d);
                        onDifficultyChanged(d);
                      },
                    ),
                ],
              ),
              if (field.hasError)
                Text(
                  field.errorText!,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
