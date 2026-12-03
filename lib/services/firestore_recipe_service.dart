import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';
import 'firebase_call.dart';
import 'recipe_service.dart';

/// RecipeService on Cloud Firestore (Phase 2 design, section 6.3):
/// recipes/{recipeId}, users/{uid}/saves/{recipeId} and
/// users/{uid}/likes/{recipeId}.
class FirestoreRecipeService implements RecipeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _recipes =>
      _db.collection('recipes');

  /// A user's saves or likes subcollection. Each document id is a recipe id.
  CollectionReference<Map<String, dynamic>> _marks(String uid, String name) =>
      _db.collection('users').doc(uid).collection(name);

  @override
  Future<List<Recipe>> fetchRecipes() {
    return firebaseCall(() async {
      final snapshot = await _recipes
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Recipe.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  @override
  String newRecipeId() => _recipes.doc().id;

  @override
  Future<Recipe> addRecipe(Recipe recipe) {
    return firebaseCall(() async {
      await _recipes.doc(recipe.id).set(recipe.toMap());
      return recipe;
    }, timeout: waitLimit);
  }

  @override
  Future<Set<String>> fetchSavedIds(String uid) => _fetchIds(uid, 'saves');

  @override
  Future<Set<String>> fetchLikedIds(String uid) => _fetchIds(uid, 'likes');

  @override
  Future<void> setSaved(String uid, String recipeId, bool saved) {
    return _setMark(uid, recipeId, 'saves', 'saveCount', saved);
  }

  @override
  Future<void> setLiked(String uid, String recipeId, bool liked) {
    return _setMark(uid, recipeId, 'likes', 'likeCount', liked);
  }

  Future<Set<String>> _fetchIds(String uid, String name) {
    return firebaseCall(() async {
      final snapshot = await _marks(uid, name).get();
      return snapshot.docs.map((doc) => doc.id).toSet();
    });
  }

  /// One batched write: the user's save/like document and the recipe's count
  /// change together or not at all. FieldValue.increment adds 1 on the
  /// server, so two users liking the same recipe at once both count.
  Future<void> _setMark(
    String uid,
    String recipeId,
    String name,
    String countField,
    bool on,
  ) {
    final batch = _db.batch();
    final mark = _marks(uid, name).doc(recipeId);
    if (on) {
      batch.set(mark, {'createdAt': FieldValue.serverTimestamp()});
    } else {
      batch.delete(mark);
    }
    batch.update(_recipes.doc(recipeId), {
      countField: FieldValue.increment(on ? 1 : -1),
    });
    return firebaseCall(batch.commit);
  }
}
