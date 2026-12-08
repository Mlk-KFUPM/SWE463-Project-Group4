import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/recipe_step.dart';
import '../providers/auth_provider.dart';
import '../providers/recipe_provider.dart';
import '../services/app_exception.dart';
import '../utils/error_messages.dart';
import '../widgets/create_recipe/basic_info_step.dart';
import '../widgets/create_recipe/ingredients_step.dart';
import '../widgets/create_recipe/published_view.dart';
import '../widgets/create_recipe/recipe_preview.dart';
import '../widgets/create_recipe/steps_step.dart';

/// S5: a three-step form, then a preview, then the success view.
/// The whole draft is local state (setState) until Publish.
class CreateRecipeScreen extends StatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  State<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends State<CreateRecipeScreen> {
  static const _previewPage = 3; // pages 0, 1 and 2 are the three steps

  // One Form per step, so Next only checks the fields of the current step.
  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());
  final _title = TextEditingController();
  final _coverLink = TextEditingController();
  final _prepTime = TextEditingController();
  final _servings = TextEditingController();
  RecipeCategory? _category;
  Difficulty? _difficulty;
  List<IngredientFields> _ingredients = [IngredientFields()];
  List<StepFields> _steps = [StepFields()];

  int _page = 0;
  bool _publishing = false;
  Recipe? _published; // set after publishing, shows the success view

  // Made once per draft, so publishing again after a failure saves the same
  // recipe instead of a copy.
  String? _recipeId;

  // Off at first. After a failed Next, each field is checked again as soon
  // as it changes, so an error goes away once the field is fixed.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // An error on screen keeps the language it was made in. When the language
    // changes, check the step again so the errors show in the new language.
    final locale = Localizations.localeOf(context);
    if (_locale != null &&
        locale != _locale &&
        _autovalidate != AutovalidateMode.disabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page < _previewPage) {
          _formKeys[_page].currentState?.validate();
        }
      });
    }
    _locale = locale;
  }

  @override
  void dispose() {
    _title.dispose();
    _coverLink.dispose();
    _prepTime.dispose();
    _servings.dispose();
    _disposeRows();
    super.dispose();
  }

  void _disposeRows() {
    for (final i in _ingredients) {
      i.dispose();
    }
    for (final s in _steps) {
      s.dispose();
    }
  }

  /// Frees a removed row's controllers after the row has left the screen.
  void _disposeLater(VoidCallback dispose) {
    WidgetsBinding.instance.addPostFrameCallback((_) => dispose());
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _next() {
    final l10n = AppLocalizations.of(context);
    if (!_formKeys[_page].currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }
    if (_page == 1 && _ingredients.isEmpty) {
      _showMessage(l10n.createNeedIngredient);
      return;
    }
    if (_page == 2 && _steps.isEmpty) {
      _showMessage(l10n.createNeedStep);
      return;
    }
    setState(() {
      _page++;
      _autovalidate = AutovalidateMode.disabled;
    });
  }

  void _back() {
    setState(() {
      _page--;
      _autovalidate = AutovalidateMode.disabled;
    });
  }

  // Empty link fields are saved as no photo.
  String? _link(TextEditingController field) {
    final text = field.text.trim();
    return text.isEmpty ? null : text;
  }

  /// The recipe as typed so far. Only called once every step is valid.
  Recipe _draft() {
    final user = context.read<AuthProvider>().user;
    return Recipe(
      id: _recipeId ?? '',
      authorId: user?.id ?? '',
      authorName: user?.name ?? '',
      title: _title.text.trim(),
      coverImageUrl: _link(_coverLink),
      category: _category!,
      prepTimeMinutes: int.parse(_prepTime.text.trim()),
      servings: int.parse(_servings.text.trim()),
      difficulty: _difficulty!,
      ingredients: [
        for (final i in _ingredients)
          Ingredient(
            quantity: double.parse(i.quantity.text.trim()),
            unit: i.unit.text.trim(),
            name: i.name.text.trim(),
          ),
      ],
      steps: [
        for (final s in _steps)
          RecipeStep(text: s.text.text.trim(), photoUrl: _link(s.photoLink)),
      ],
      createdAt: DateTime.now(),
    );
  }

  Future<void> _publish() async {
    final recipes = context.read<RecipeProvider>();
    final l10n = AppLocalizations.of(context);
    _recipeId ??= recipes.newRecipeId();
    final recipe = _draft();
    setState(() => _publishing = true);
    try {
      await recipes.addRecipe(recipe);
      if (!mounted) return;
      setState(() => _published = recipe);
    } catch (e) {
      // Everything typed stays, so the user can try again.
      if (!mounted) return;
      final error = e is AppException ? e.error : AppError.unknown;
      _showMessage(l10n.createPublishFailed(errorMessage(context, error)));
    }
    if (mounted) setState(() => _publishing = false);
  }

  void _createAnother() {
    // The form is not on screen now (the success view is), so the old rows
    // can be freed at once.
    _disposeRows();
    setState(() {
      _title.clear();
      _coverLink.clear();
      _prepTime.clear();
      _servings.clear();
      _category = null;
      _difficulty = null;
      _ingredients = [IngredientFields()];
      _steps = [StepFields()];
      _page = 0;
      _recipeId = null;
      _published = null;
    });
  }

  Widget _currentStep() {
    return switch (_page) {
      0 => BasicInfoStep(
        title: _title,
        coverLink: _coverLink,
        prepTime: _prepTime,
        servings: _servings,
        category: _category,
        difficulty: _difficulty,
        onCategoryChanged: (value) => setState(() => _category = value),
        onDifficultyChanged: (value) => setState(() => _difficulty = value),
      ),
      1 => IngredientsStep(
        ingredients: _ingredients,
        onAdd: () => setState(() => _ingredients.add(IngredientFields())),
        onRemove: (row) {
          setState(() => _ingredients.remove(row));
          _disposeLater(row.dispose);
        },
      ),
      _ => StepsStep(
        steps: _steps,
        onAdd: () => setState(() => _steps.add(StepFields())),
        onRemove: (step) {
          setState(() => _steps.remove(step));
          _disposeLater(step.dispose);
        },
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final published = _published;
    if (published != null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.createTitle)),
        body: PublishedView(
          title: published.title,
          onViewRecipe: () => context.push('/recipe/${published.id}'),
          onCreateAnother: _createAnother,
        ),
      );
    }

    final onPreview = _page == _previewPage;
    final stepNames = [
      l10n.createStepBasic,
      l10n.createStepIngredients,
      l10n.createStepSteps,
    ];
    final nextLabel = switch (_page) {
      2 => l10n.createPreview,
      _previewPage => l10n.createPublish,
      _ => l10n.createNext,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(onPreview ? l10n.createPreview : l10n.createTitle),
      ),
      body: Column(
        children: [
          if (!onPreview)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.createStepOf(_page + 1, stepNames[_page])),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: (_page + 1) / 3),
                ],
              ),
            ),
          Expanded(
            child: onPreview
                ? RecipePreview(recipe: _draft())
                : Form(
                    key: _formKeys[_page],
                    autovalidateMode: _autovalidate,
                    child: _currentStep(),
                  ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Row(
              children: [
                if (_page > 0) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _publishing ? null : _back,
                      child: Text(l10n.createBack),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _publishing
                        ? null
                        : (onPreview ? _publish : _next),
                    child: _publishing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(nextLabel),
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
