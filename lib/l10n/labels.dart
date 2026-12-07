import 'package:flutter/widgets.dart';

import '../models/recipe.dart';
import 'app_localizations.dart';

/// Translated category name, so every screen shows the same text.
/// Use it as: recipe.category.label(context)
extension RecipeCategoryLabel on RecipeCategory {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      RecipeCategory.mainDish => l10n.categoryMainDish,
      RecipeCategory.appetiser => l10n.categoryAppetiser,
      RecipeCategory.dessert => l10n.categoryDessert,
      RecipeCategory.drink => l10n.categoryDrink,
    };
  }
}

/// Translated difficulty name. Use it as: recipe.difficulty.label(context)
extension DifficultyLabel on Difficulty {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (this) {
      Difficulty.easy => l10n.difficultyEasy,
      Difficulty.medium => l10n.difficultyMedium,
      Difficulty.hard => l10n.difficultyHard,
    };
  }
}
