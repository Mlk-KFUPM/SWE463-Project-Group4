// S6 profile: the Published and Saved tabs, another user's profile and
// the language setting.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sufrah/models/recipe.dart';
import 'package:sufrah/providers/recipe_provider.dart';

import 'helpers/test_app.dart';

/// The fake service only has Test User's recipes, so this adds one by
/// another author (Sara, id u2).
Future<void> addSaraRecipe(WidgetTester tester) async {
  final adding = readProvider<RecipeProvider>(tester).addRecipe(
    Recipe(
      id: '',
      authorId: 'u2',
      authorName: 'Sara',
      title: 'Sambousek',
      category: RecipeCategory.appetiser,
      prepTimeMinutes: 30,
      servings: 4,
      difficulty: Difficulty.easy,
      ingredients: const [],
      steps: const [],
      createdAt: DateTime(2026, 11, 4),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await adding;
  await tester.pumpAndSettle();
}

Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(tab('Profile'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a saved recipe appears in the Saved tab', (tester) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    await openProfile(tester);
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('No saved recipes yet'), findsOneWidget);

    // Like tapping save on S4: RecipeProvider updates savedIds at once.
    final recipes = readProvider<RecipeProvider>(tester);
    final saving = recipes.toggleSave(recipes.findById('r2')!);
    await tester.pump(const Duration(seconds: 1));
    await saving;
    await tester.pumpAndSettle();

    expect(find.text('No saved recipes yet'), findsNothing);
    expect(find.text('Luqaimat'), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsNothing);

    // Tapping it opens the recipe details.
    await tester.tap(find.text('Luqaimat'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Recipe details'), findsOneWidget);
  });

  testWidgets('Published lists only my recipes with their save count', (
    tester,
  ) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    await addSaraRecipe(tester);
    await openProfile(tester);

    expect(find.text('2 recipes'), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsOneWidget);
    expect(find.text('Luqaimat'), findsOneWidget);
    expect(find.text('Sambousek'), findsNothing);
    expect(find.text('Not saved yet'), findsNWidgets(2));
  });

  testWidgets('/user/<id> shows only that author, with a back arrow', (
    tester,
  ) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    await addSaraRecipe(tester);
    await openProfile(tester);

    final context = tester.element(find.byType(Scaffold).first);
    context.push('/user/u2');
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Sara'), findsOneWidget);
    expect(find.text('1 recipe'), findsOneWidget);
    expect(find.text('Sambousek'), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
    expect(find.byTooltip('Settings'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
  });

  testWidgets('choosing Arabic in the settings sheet switches the app', (
    tester,
  ) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    await openProfile(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    // The sheet and the screen behind it switch at once.
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(find.text('وصفاتي'), findsOneWidget);
    expect(find.text('وصفتان'), findsOneWidget);
    expect(tab('حسابي'), findsOneWidget);
    final screen = tester.element(find.byType(TabBar));
    expect(Directionality.of(screen), TextDirection.rtl);
  });
}
