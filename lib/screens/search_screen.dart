import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../services/app_exception.dart';
import '../utils/error_messages.dart';
import '../widgets/recipe_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// The choices of the prep time filter, in minutes.
  static const _prepTimeLimits = [30, 60];

  // Local UI state: only this screen needs it, so it stays here.
  // For the three filters, null means no filter.
  String _query = '';
  RecipeCategory? _selectedCategory;
  Difficulty? _selectedDifficulty;
  int? _maxMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<RecipeProvider>();
    // Spaces typed before or after the text are ignored.
    final query = _query.trim().toLowerCase();

    // Keep recipes whose title or one of its ingredients contains the text
    // AND that match every selected chip.
    final results = provider.recipes.where((recipe) {
      final matchesText =
          recipe.title.toLowerCase().contains(query) ||
          recipe.ingredients.any((i) => i.name.toLowerCase().contains(query));
      final matchesCategory =
          _selectedCategory == null || recipe.category == _selectedCategory;
      final matchesDifficulty =
          _selectedDifficulty == null ||
          recipe.difficulty == _selectedDifficulty;
      final maxMinutes = _maxMinutes;
      final matchesTime =
          maxMinutes == null || recipe.prepTimeMinutes <= maxMinutes;
      return matchesText && matchesCategory && matchesDifficulty && matchesTime;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
            ),
          ),
          // Tapping the selected chip again clears that filter.
          _ChipRow(
            children: [
              for (final category in RecipeCategory.values)
                ChoiceChip(
                  label: Text(category.label(context)),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = selected ? category : null;
                    });
                  },
                ),
            ],
          ),
          _ChipRow(
            children: [
              for (final difficulty in Difficulty.values)
                ChoiceChip(
                  label: Text(difficulty.label(context)),
                  selected: _selectedDifficulty == difficulty,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDifficulty = selected ? difficulty : null;
                    });
                  },
                ),
              for (final minutes in _prepTimeLimits)
                ChoiceChip(
                  label: Text(l10n.searchMaxMinutes(minutes)),
                  selected: _maxMinutes == minutes,
                  onSelected: (selected) {
                    setState(() {
                      _maxMinutes = selected ? minutes : null;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildResults(provider, results)),
        ],
      ),
    );
  }

  Widget _buildResults(RecipeProvider provider, List<Recipe> results) {
    final l10n = AppLocalizations.of(context);
    if (provider.status == LoadStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    // Same message and retry button as the Discover feed, instead of
    // "No results" when the recipes could not be loaded.
    if (provider.status == LoadStatus.error) {
      final message = errorMessage(context, provider.error ?? AppError.unknown);
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<RecipeProvider>().loadRecipes(),
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      );
    }
    if (results.isEmpty) {
      return Center(child: Text(l10n.searchNoResults));
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final recipe = results[index];
        return RecipeCard(
          recipe: recipe,
          onTap: () => context.push('/recipe/${recipe.id}'),
        );
      },
    );
  }
}

/// One row of filter chips. It scrolls sideways, so the chips never wrap
/// onto more lines and push the results off a small screen.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (final chip in children)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: chip,
              ),
          ],
        ),
      ),
    );
  }
}
