import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../models/recipe_step.dart';
import '../services/app_exception.dart';
import '../services/recipe_service.dart';
import '../services/storage_service.dart';

enum LoadStatus { loading, loaded, empty, error }

/// Shared recipe state used by S2 to S6: the recipe list and the signed-in
/// user's saved and liked recipe ids.
class RecipeProvider extends ChangeNotifier {
  /// [storage] is only given by the tests; the app uses Firebase Storage.
  RecipeProvider(this._service, {StorageService? storage})
    : _storage = storage ?? FirebaseStorageService();

  final RecipeService _service;
  final StorageService _storage;

  List<Recipe> recipes = [];
  LoadStatus status = LoadStatus.loading;
  AppError? error;
  Set<String> savedIds = {};
  Set<String> likedIds = {};

  /// The signed-in user's id. SufrahApp sets it whenever AuthProvider changes.
  String? _uid;

  bool isSaved(String id) => savedIds.contains(id);

  bool isLiked(String id) => likedIds.contains(id);

  /// Loads the new user's recipes, saves and likes, or clears everything
  /// after sign out. Does nothing if the user did not change.
  Future<void> setUser(String? uid) async {
    if (uid == _uid) return;
    _uid = uid;
    if (uid == null) {
      recipes = [];
      savedIds = {};
      likedIds = {};
      status = LoadStatus.loading;
      error = null;
      notifyListeners();
      return;
    }
    await loadRecipes();
  }

  Future<void> loadRecipes() async {
    final uid = _uid;
    if (uid == null) return; // the security rules need a signed-in user
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final loaded = await _service.fetchRecipes();
      final saved = await _service.fetchSavedIds(uid);
      final liked = await _service.fetchLikedIds(uid);
      if (uid != _uid) return; // the user signed out while loading
      recipes = loaded;
      savedIds = saved;
      likedIds = liked;
      status = loaded.isEmpty ? LoadStatus.empty : LoadStatus.loaded;
    } catch (e) {
      if (uid != _uid) return;
      error = e is AppException ? e.error : AppError.unknown;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// A new recipe id, made before publishing so photos can be stored
  /// under it and trying again saves the same document.
  String newRecipeId() => _service.newRecipeId();

  /// Throws an AppException if saving fails, so S5 can show the message.
  Future<void> addRecipe(Recipe recipe) async {
    final withId = recipe.id.isEmpty
        ? recipe.copyWith(id: newRecipeId())
        : recipe;
    final saved = await _service.addRecipe(withId);
    recipes = [saved, ...recipes];
    status = LoadStatus.loaded;
    notifyListeners();
  }

  /// Publishes a recipe from S5. [draft] already has its id (newRecipeId),
  /// so the photos are stored under it. [stepPhotos] maps a step's index to
  /// its photo. The photos are uploaded first and the recipe is saved last,
  /// so nothing is published until every photo is uploaded. Throws an
  /// AppException if any part fails.
  Future<Recipe> publishRecipe(
    Recipe draft, {
    Uint8List? cover,
    Map<int, Uint8List> stepPhotos = const {},
  }) async {
    // Fixed file names, so trying again replaces the same files.
    String? coverUrl;
    if (cover != null) {
      coverUrl = await _storage.uploadRecipePhoto(draft.id, 'cover.jpg', cover);
    }
    final steps = <RecipeStep>[];
    for (var i = 0; i < draft.steps.length; i++) {
      final photo = stepPhotos[i];
      steps.add(
        RecipeStep(
          text: draft.steps[i].text,
          photoUrl: photo == null
              ? null
              : await _storage.uploadRecipePhoto(draft.id, 'step$i.jpg', photo),
        ),
      );
    }
    final recipe = Recipe(
      id: draft.id,
      authorId: draft.authorId,
      authorName: draft.authorName,
      title: draft.title,
      category: draft.category,
      prepTimeMinutes: draft.prepTimeMinutes,
      servings: draft.servings,
      difficulty: draft.difficulty,
      coverImageUrl: coverUrl,
      ingredients: draft.ingredients,
      steps: steps,
      createdAt: draft.createdAt,
    );
    await addRecipe(recipe);
    return recipe;
  }

  Recipe? findById(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Saves or unsaves the recipe. Every screen updates at once, then the
  /// change is sent to the service. If that fails, the change is undone and
  /// the error is thrown again so the screen can show a SnackBar.
  Future<void> toggleSave(Recipe recipe) async {
    final uid = _uid;
    if (uid == null) return;
    final save = !isSaved(recipe.id);
    _markSaved(recipe.id, save);
    try {
      await _service.setSaved(uid, recipe.id, save);
    } catch (_) {
      _markSaved(recipe.id, !save);
      rethrow;
    }
  }

  /// Likes or unlikes the recipe, the same way as [toggleSave].
  Future<void> toggleLike(Recipe recipe) async {
    final uid = _uid;
    if (uid == null) return;
    final like = !isLiked(recipe.id);
    _markLiked(recipe.id, like);
    try {
      await _service.setLiked(uid, recipe.id, like);
    } catch (_) {
      _markLiked(recipe.id, !like);
      rethrow;
    }
  }

  void _markSaved(String id, bool save) {
    if (save) {
      savedIds.add(id);
    } else {
      savedIds.remove(id);
    }
    _changeRecipe(
      id,
      (r) => r.copyWith(saveCount: r.saveCount + (save ? 1 : -1)),
    );
  }

  void _markLiked(String id, bool like) {
    if (like) {
      likedIds.add(id);
    } else {
      likedIds.remove(id);
    }
    _changeRecipe(
      id,
      (r) => r.copyWith(likeCount: r.likeCount + (like ? 1 : -1)),
    );
  }

  /// Puts a changed copy of one recipe in the list and tells every screen.
  void _changeRecipe(String id, Recipe Function(Recipe) change) {
    recipes = [for (final r in recipes) r.id == id ? change(r) : r];
    notifyListeners();
  }
}
