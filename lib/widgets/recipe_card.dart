import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../services/app_exception.dart';
import '../utils/error_messages.dart';

/// One recipe in a list, with its cover photo and the like and save buttons.
/// Used by the Discover feed (S2), Search (S3) and the profile tabs (S6).
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({super.key, required this.recipe, required this.onTap});

  // Runs a save or like. The provider updates every screen at once and undoes
  // the change if it fails; then we tell the user why.
  Future<void> _toggle(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    try {
      await change();
    } catch (e) {
      // The card may be gone by now, for example after unsaving it in the
      // Saved tab.
      if (!context.mounted) return;
      final error = e is AppException ? e.error : AppError.unknown;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(context, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // watch: the heart and bookmark change as soon as the provider changes,
    // even when the like or save was made on another screen.
    final provider = context.watch<RecipeProvider>();
    final liked = provider.isLiked(recipe.id);
    final saved = provider.isSaved(recipe.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      // Keeps the tap ripple inside the card's rounded corners.
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, top: 8, end: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: _Thumbnail(url: recipe.coverImageUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.cardBy(recipe.authorName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${recipe.category.label(context)} · '
                      '${l10n.detailsMinutes(recipe.prepTimeMinutes)} · '
                      '${recipe.difficulty.label(context)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: liked
                              ? l10n.detailsUnlike
                              : l10n.detailsLike,
                          icon: liked
                              ? const Icon(Icons.favorite, color: Colors.red)
                              : const Icon(Icons.favorite_border),
                          onPressed: () => _toggle(
                            context,
                            () => provider.toggleLike(recipe),
                          ),
                        ),
                        Text('${recipe.likeCount}'),
                        const Spacer(),
                        IconButton(
                          tooltip: saved
                              ? l10n.detailsUnsave
                              : l10n.detailsSave,
                          icon: Icon(
                            saved ? Icons.bookmark : Icons.bookmark_border,
                          ),
                          onPressed: () => _toggle(
                            context,
                            () => provider.toggleSave(recipe),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small cover photo on a card. Shows a food icon when the recipe has
/// no photo or the photo cannot be loaded (for example offline).
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final noPhoto = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.restaurant_menu)),
    );
    final url = this.url;
    if (url == null) return noPhoto;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => noPhoto,
    );
  }
}
