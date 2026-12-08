// Unit tests for the data models: the Firestore round trip and the servings
// calculation used by S4.
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/models/app_user.dart';
import 'package:sufrah/models/ingredient.dart';
import 'package:sufrah/models/recipe.dart';
import 'package:sufrah/models/recipe_step.dart';

void main() {
  test('Recipe is the same after toMap and fromMap', () {
    final recipe = Recipe(
      id: 'r9',
      authorId: 'u1',
      authorName: 'Test User',
      title: 'Mint Tea',
      category: RecipeCategory.drink,
      prepTimeMinutes: 10,
      servings: 2,
      difficulty: Difficulty.easy,
      coverImageUrl: 'https://example.com/cover.jpg',
      ingredients: const [Ingredient(quantity: 3, unit: 'cups', name: 'Water')],
      steps: const [
        RecipeStep(
          text: 'Boil the water.',
          photoUrl: 'https://example.com/1.jpg',
        ),
        RecipeStep(text: 'Add the mint.'),
      ],
      likeCount: 4,
      saveCount: 2,
      createdAt: DateTime(2026, 12, 1, 18, 30),
    );

    final copy = Recipe.fromMap(recipe.id, recipe.toMap());

    expect(copy.id, 'r9');
    expect(copy.authorId, 'u1');
    expect(copy.authorName, 'Test User');
    expect(copy.title, 'Mint Tea');
    expect(copy.category, RecipeCategory.drink);
    expect(copy.prepTimeMinutes, 10);
    expect(copy.servings, 2);
    expect(copy.difficulty, Difficulty.easy);
    expect(copy.coverImageUrl, 'https://example.com/cover.jpg');
    expect(copy.ingredients.single.name, 'Water');
    expect(copy.ingredients.single.quantity, 3);
    expect(copy.steps.map((s) => s.text), ['Boil the water.', 'Add the mint.']);
    expect(copy.steps.first.photoUrl, 'https://example.com/1.jpg');
    expect(copy.steps.last.photoUrl, isNull);
    expect(copy.likeCount, 4);
    expect(copy.saveCount, 2);
    expect(copy.createdAt, recipe.createdAt);
  });

  test('copyWith changes only the id and the counts', () {
    final recipe = Recipe.fromMap('r1', {
      'authorId': 'u1',
      'title': 'Luqaimat',
      'category': 'dessert',
      'prepTimeMinutes': 45,
      'servings': 6,
      'difficulty': 'easy',
    });

    final liked = recipe.copyWith(likeCount: 1);

    expect(liked.likeCount, 1);
    expect(liked.saveCount, 0);
    expect(liked.id, 'r1');
    expect(liked.title, 'Luqaimat');
    expect(liked.ingredients, isEmpty);
  });

  test('AppUser is the same after toMap and fromMap', () {
    final user = AppUser(
      id: 'u1',
      name: 'sara',
      createdAt: DateTime(2026, 11, 1),
    );

    final copy = AppUser.fromMap(user.id, user.toMap());

    expect(copy.name, 'sara');
    expect(copy.createdAt, user.createdAt);
    expect(copy.initial, 'S');
  });

  test('Ingredient.scaledQuantity scales with the servings', () {
    const chicken = Ingredient(quantity: 1.5, unit: 'kg', name: 'Chicken');

    expect(chicken.scaledQuantity(4, 4), 1.5);
    expect(chicken.scaledQuantity(4, 8), 3);
    expect(chicken.scaledQuantity(4, 2), 0.75);
    expect(chicken.scaledQuantity(4, 1), 0.375);
  });

  test(
    'Ingredient.scaledQuantity keeps the quantity when baseServings is 0',
    () {
      const flour = Ingredient(quantity: 2, unit: 'cups', name: 'Flour');

      expect(flour.scaledQuantity(0, 4), 2);
    },
  );
}
