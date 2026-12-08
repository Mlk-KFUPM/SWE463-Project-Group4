import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../providers/recipe_provider.dart';
import '../services/app_exception.dart';
import '../utils/content_direction.dart';
import '../utils/error_messages.dart';

class RecipeDetailsScreen extends StatefulWidget {
  const RecipeDetailsScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  // Servings picked with the stepper. Null means the user has not changed it
  // yet, so we use the recipe's own servings.
  int? _selectedServings;

  // Shows 3.0 as "3" and 1.875 as "1.9".
  String _formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    return quantity.toStringAsFixed(1);
  }

  // Runs a save or like. The provider updates every screen at once and undoes
  // the change if it fails; then we tell the user why.
  Future<void> _toggle(Future<void> Function() change) async {
    try {
      await change();
    } catch (e) {
      if (!mounted) return;
      final error = e is AppException ? e.error : AppError.unknown;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(context, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<RecipeProvider>();
    final recipe = provider.findById(widget.recipeId);

    if (provider.status == LoadStatus.loading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.detailsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.detailsTitle)),
        body: Center(child: Text(l10n.detailsNotFound)),
      );
    }

    final theme = Theme.of(context);
    final servings = _selectedServings ?? recipe.servings;
    final saved = provider.isSaved(recipe.id);
    final liked = provider.isLiked(recipe.id);
    final initial = recipe.authorName.isEmpty
        ? '?'
        : recipe.authorName[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.detailsTitle),
        actions: [
          IconButton(
            tooltip: saved ? l10n.detailsUnsave : l10n.detailsSave,
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => _toggle(() => provider.toggleSave(recipe)),
          ),
          IconButton(
            tooltip: liked ? l10n.detailsUnlike : l10n.detailsLike,
            icon: liked
                ? const Icon(Icons.favorite, color: Colors.red)
                : const Icon(Icons.favorite_border),
            onPressed: () => _toggle(() => provider.toggleLike(recipe)),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _Photo(url: recipe.coverImageUrl),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: theme.textTheme.headlineSmall,
                  textDirection: contentDirection(recipe.title),
                ),
                const SizedBox(height: 12),

                // The author (tap to open their profile) and the like count.
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => context.push('/user/${recipe.authorId}'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 16, child: Text(initial)),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  recipe.authorName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    // The key lets the tests find this number.
                    Text('${recipe.likeCount}', key: const Key('likeCount')),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(label: Text(recipe.category.label(context))),
                    Chip(
                      label: Text(l10n.detailsMinutes(recipe.prepTimeMinutes)),
                    ),
                    Chip(label: Text(recipe.difficulty.label(context))),
                  ],
                ),
                const SizedBox(height: 16),

                // Servings stepper
                Container(
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.detailsServings,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: l10n.detailsFewerServings,
                        icon: const Icon(Icons.remove),
                        // Disabled at 1 so servings never go below the minimum.
                        onPressed: servings > 1
                            ? () => setState(
                                () => _selectedServings = servings - 1,
                              )
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '$servings',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: l10n.detailsMoreServings,
                        icon: const Icon(Icons.add),
                        onPressed: () =>
                            setState(() => _selectedServings = servings + 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  l10n.detailsIngredients,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final ingredient in recipe.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '• ${_formatQuantity(ingredient.scaledQuantity(recipe.servings, servings))} '
                      '${ingredient.unit} ${ingredient.name}',
                      textDirection: contentDirection(
                        '${ingredient.unit} ${ingredient.name}',
                      ),
                    ),
                  ),
                const Divider(height: 32),

                Text(l10n.detailsSteps, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (var i = 0; i < recipe.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(radius: 14, child: Text('${i + 1}')),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.steps[i].text,
                                textDirection: contentDirection(
                                  recipe.steps[i].text,
                                ),
                              ),
                              if (recipe.steps[i].photoUrl != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: _Photo(
                                        url: recipe.steps[i].photoUrl,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A cover or step photo. Shows a spinner while it loads, and a food icon
/// when there is no photo or it cannot be loaded.
class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final noPhoto = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.restaurant, size: 48)),
    );
    final url = this.url;
    if (url == null) return noPhoto;
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
      errorWidget: (_, _, _) => noPhoto,
    );
  }
}
