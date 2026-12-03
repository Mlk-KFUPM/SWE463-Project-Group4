import '../models/recipe.dart';

/// Recipe data used by RecipeProvider.
/// FirestoreRecipeService is the real one; the tests use FakeRecipeService.
/// Every failure is thrown as an AppException.
abstract class RecipeService {
  /// All recipes, newest first.
  Future<List<Recipe>> fetchRecipes();

  /// A new, unused recipe id. It is made on the device, so it works offline.
  String newRecipeId();

  /// Saves the recipe under its own id, so trying again cannot make a copy.
  Future<Recipe> addRecipe(Recipe recipe);

  /// Ids of the recipes this user has saved.
  Future<Set<String>> fetchSavedIds(String uid);

  /// Ids of the recipes this user has liked.
  Future<Set<String>> fetchLikedIds(String uid);

  /// Saves or unsaves the recipe, and changes its saveCount by 1.
  Future<void> setSaved(String uid, String recipeId, bool saved);

  /// Likes or unlikes the recipe, and changes its likeCount by 1.
  Future<void> setLiked(String uid, String recipeId, bool liked);
}
