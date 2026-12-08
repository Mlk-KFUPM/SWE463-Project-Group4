// Unit tests for RecipeProvider on the fake service: loading, save and like
// (with undo when the service fails), adding a recipe and signing out.
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/providers/recipe_provider.dart';
import 'package:sufrah/services/app_exception.dart';

import 'fakes/fake_recipe_service.dart';

void main() {
  late FakeRecipeService service;
  late RecipeProvider provider;

  setUp(() async {
    service = FakeRecipeService(delay: Duration.zero);
    provider = RecipeProvider(service);
    await provider.setUser('u1');
  });

  test('setUser loads the recipes, newest first', () {
    expect(provider.status, LoadStatus.loaded);
    expect(provider.recipes.map((r) => r.title), ['Chicken Kabsa', 'Luqaimat']);
    expect(provider.error, isNull);
  });

  test('toggleLike adds the id and raises likeCount at once', () async {
    final recipe = provider.recipes.first;
    var notified = 0;
    provider.addListener(() => notified++);

    await provider.toggleLike(recipe);

    expect(provider.isLiked(recipe.id), isTrue);
    expect(provider.findById(recipe.id)!.likeCount, 1);
    expect(notified, greaterThan(0));

    // The like was sent to the service, so it is still there after a reload.
    await provider.loadRecipes();
    expect(provider.isLiked(recipe.id), isTrue);
    expect(provider.findById(recipe.id)!.likeCount, 1);
  });

  test('toggleLike again removes the like', () async {
    final recipe = provider.recipes.first;
    await provider.toggleLike(recipe);
    await provider.toggleLike(provider.findById(recipe.id)!);

    expect(provider.isLiked(recipe.id), isFalse);
    expect(provider.findById(recipe.id)!.likeCount, 0);
  });

  test('toggleLike undoes both changes when the service throws', () async {
    final recipe = provider.recipes.first;
    service.simulateError = true;

    await expectLater(
      provider.toggleLike(recipe),
      throwsA(
        isA<AppException>().having((e) => e.error, 'error', AppError.network),
      ),
    );
    expect(provider.isLiked(recipe.id), isFalse);
    expect(provider.findById(recipe.id)!.likeCount, 0);
  });

  test('toggleSave adds the id and raises saveCount', () async {
    final recipe = provider.recipes.last;
    await provider.toggleSave(recipe);

    expect(provider.isSaved(recipe.id), isTrue);
    expect(provider.savedIds, {recipe.id});
    expect(provider.findById(recipe.id)!.saveCount, 1);
  });

  test(
    'setUser(null) clears the recipes and the saved and liked ids',
    () async {
      await provider.toggleSave(provider.recipes.first);
      await provider.toggleLike(provider.recipes.first);

      await provider.setUser(null);

      expect(provider.recipes, isEmpty);
      expect(provider.savedIds, isEmpty);
      expect(provider.likedIds, isEmpty);
    },
  );

  test('loadRecipes ends in the error status with AppError.network', () async {
    service.simulateError = true;
    await provider.loadRecipes();

    expect(provider.status, LoadStatus.error);
    expect(provider.error, AppError.network);
  });

  test(
    'addRecipe gives a recipe without an id a new one and puts it first',
    () async {
      final draft = provider.recipes.last.copyWith(id: '');
      await provider.addRecipe(draft);

      expect(provider.recipes.first.id, isNotEmpty);
      expect(provider.recipes.first.id, isNot(draft.id));
      expect(provider.recipes, hasLength(3));
    },
  );
}
