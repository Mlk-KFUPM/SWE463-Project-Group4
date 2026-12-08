import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/recipe.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';

/// S6. Without [userId] (the Profile tab) it shows my own profile with the
/// Published and Saved tabs. With another user's id (the /user/:id route)
/// it shows only that user's published recipes.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final recipeProvider = context.watch<RecipeProvider>();

    // The recipes are already loaded for the feed, so we filter them here
    // instead of reading Firestore again.
    final id = userId ?? user?.id;
    final published = recipeProvider.recipes
        .where((r) => r.authorId == id)
        .toList();

    if (id != user?.id) {
      final name = published.isEmpty ? '' : published.first.authorName;
      return Scaffold(
        // The route is pushed, so the AppBar shows a back arrow.
        appBar: AppBar(title: Text(name)),
        body: Column(
          children: [
            _Header(
              initial: name.isEmpty ? '?' : name[0].toUpperCase(),
              name: name,
              recipeCount: published.length,
            ),
            Expanded(
              child: _RecipeList(
                recipes: published,
                empty: Text(l10n.profileNoRecipes),
              ),
            ),
          ],
        ),
      );
    }

    final saved = recipeProvider.recipes
        .where((r) => recipeProvider.isSaved(r.id))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.profileTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: l10n.profileSettings,
              onPressed: () => _showSettings(context),
            ),
          ],
        ),
        body: Column(
          children: [
            _Header(
              initial: user?.initial ?? '?',
              name: user?.name ?? '',
              recipeCount: published.length,
            ),
            TabBar(
              tabs: [
                Tab(text: l10n.profilePublished),
                Tab(text: l10n.profileSaved),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _RecipeList(
                    recipes: published,
                    showSaveCount: true,
                    empty: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.profileNoPublished),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => context.go('/create'),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.profileCreateRecipe),
                        ),
                      ],
                    ),
                  ),
                  _RecipeList(recipes: saved, empty: Text(l10n.profileNoSaved)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        // watch() rebuilds the sheet when the language changes, so the
        // sheet itself switches language at once too.
        final locale = sheetContext.watch<LocaleProvider>().locale;
        final l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.profileLanguage,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                // Each language is written in its own language, so these
                // two names are the same in both ARB files and stay here.
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                  ],
                  selected: {locale.languageCode},
                  onSelectionChanged: (selection) => sheetContext
                      .read<LocaleProvider>()
                      .setLocale(Locale(selection.first)),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsetsDirectional.zero,
                  leading: const Icon(Icons.email),
                  title: Text(sheetContext.read<AuthProvider>().email ?? ''),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    // Close the sheet, then sign out. The router redirect
                    // sees the change and opens S1.
                    Navigator.pop(sheetContext);
                    context.read<AuthProvider>().signOut();
                  },
                  icon: const Icon(Icons.logout),
                  label: Text(l10n.profileSignOut),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The avatar, the name and "N recipes" at the top of the profile.
class _Header extends StatelessWidget {
  const _Header({
    required this.initial,
    required this.name,
    required this.recipeCount,
  });

  final String initial;
  final String name;
  final int recipeCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            child: Text(initial, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: 8),
          Text(name, style: Theme.of(context).textTheme.titleLarge),
          Text(AppLocalizations.of(context).profileRecipeCount(recipeCount)),
        ],
      ),
    );
  }
}

/// A list of recipe cards, or [empty] when there are none.
class _RecipeList extends StatelessWidget {
  const _RecipeList({
    required this.recipes,
    required this.empty,
    this.showSaveCount = false,
  });

  final List<Recipe> recipes;
  final Widget empty;
  final bool showSaveCount;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: empty,
        ),
      );
    }
    return ListView.builder(
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        final card = RecipeCard(
          recipe: recipe,
          onTap: () => context.push('/recipe/${recipe.id}'),
        );
        if (!showSaveCount) return card;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            card,
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 24, bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.bookmark, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    AppLocalizations.of(context)
                        .profileSaveCount(recipe.saveCount),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
