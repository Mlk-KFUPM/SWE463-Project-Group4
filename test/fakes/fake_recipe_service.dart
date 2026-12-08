import 'package:sufrah/models/ingredient.dart';
import 'package:sufrah/models/recipe.dart';
import 'package:sufrah/models/recipe_step.dart';
import 'package:sufrah/services/app_exception.dart';
import 'package:sufrah/services/recipe_service.dart';

/// In-memory RecipeService for the tests (the Phase 3 service).
/// It starts with two recipes by Test User, without photos.
class FakeRecipeService implements RecipeService {
  FakeRecipeService({this.delay = const Duration(seconds: 1)});

  /// How long each call waits, like a network call.
  final Duration delay;

  /// Set to true to make every call fail like a lost connection.
  bool simulateError = false;

  final List<Recipe> _recipes = [
    Recipe(
      id: 'r1',
      authorId: 'u1',
      authorName: 'Test User',
      title: 'Chicken Kabsa',
      category: RecipeCategory.mainDish,
      prepTimeMinutes: 90,
      servings: 4,
      difficulty: Difficulty.medium,
      ingredients: const [
        Ingredient(quantity: 1.5, unit: 'kg', name: 'Chicken'),
        Ingredient(quantity: 3, unit: 'cups', name: 'Basmati rice'),
        Ingredient(quantity: 2, unit: 'tbsp', name: 'Kabsa spices'),
      ],
      steps: const [
        RecipeStep(text: 'Brown the chicken with onion and spices.'),
        RecipeStep(text: 'Add water and cook the chicken until tender.'),
        RecipeStep(text: 'Add the rice and cook on low heat for 30 minutes.'),
      ],
      createdAt: DateTime(2026, 11, 2),
    ),
    Recipe(
      id: 'r2',
      authorId: 'u1',
      authorName: 'Test User',
      title: 'Luqaimat',
      category: RecipeCategory.dessert,
      prepTimeMinutes: 45,
      servings: 6,
      difficulty: Difficulty.easy,
      ingredients: const [
        Ingredient(quantity: 2, unit: 'cups', name: 'Flour'),
        Ingredient(quantity: 1, unit: 'tbsp', name: 'Yeast'),
        Ingredient(quantity: 0.5, unit: 'cup', name: 'Date syrup'),
      ],
      steps: const [
        RecipeStep(text: 'Mix flour, yeast and warm water, then let it rise.'),
        RecipeStep(text: 'Fry small balls of dough until golden.'),
        RecipeStep(text: 'Pour date syrup on top and serve.'),
      ],
      createdAt: DateTime(2026, 11, 3),
    ),
  ];

  // uid -> ids of the recipes that user saved or liked.
  final Map<String, Set<String>> _saves = {};
  final Map<String, Set<String>> _likes = {};
  int _nextId = 3;

  Future<void> _wait() async {
    await Future.delayed(delay);
    if (simulateError) throw const AppException(AppError.network);
  }

  @override
  Future<List<Recipe>> fetchRecipes() async {
    await _wait();
    return List.of(_recipes);
  }

  @override
  String newRecipeId() => 'r${_nextId++}';

  @override
  Future<Recipe> addRecipe(Recipe recipe) async {
    await _wait();
    // Like set() on the same id: saving again replaces, never copies.
    _recipes.removeWhere((r) => r.id == recipe.id);
    _recipes.insert(0, recipe);
    return recipe;
  }

  @override
  Future<Set<String>> fetchSavedIds(String uid) async {
    await _wait();
    return {...?_saves[uid]};
  }

  @override
  Future<Set<String>> fetchLikedIds(String uid) async {
    await _wait();
    return {...?_likes[uid]};
  }

  @override
  Future<void> setSaved(String uid, String recipeId, bool saved) async {
    await _wait();
    final ids = _saves.putIfAbsent(uid, () => {});
    if (saved ? ids.add(recipeId) : ids.remove(recipeId)) {
      _changeRecipe(
        recipeId,
        (r) => r.copyWith(saveCount: r.saveCount + (saved ? 1 : -1)),
      );
    }
  }

  @override
  Future<void> setLiked(String uid, String recipeId, bool liked) async {
    await _wait();
    final ids = _likes.putIfAbsent(uid, () => {});
    if (liked ? ids.add(recipeId) : ids.remove(recipeId)) {
      _changeRecipe(
        recipeId,
        (r) => r.copyWith(likeCount: r.likeCount + (liked ? 1 : -1)),
      );
    }
  }

  void _changeRecipe(String id, Recipe Function(Recipe) change) {
    final index = _recipes.indexWhere((r) => r.id == id);
    if (index != -1) _recipes[index] = change(_recipes[index]);
  }
}
