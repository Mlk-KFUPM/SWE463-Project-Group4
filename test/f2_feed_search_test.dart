// F2 Discover feed and search.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/providers/recipe_provider.dart';
import 'package:sufrah/widgets/recipe_card.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('F2 search: title, category chips, spaces and load error', (
    tester,
  ) async {
    final app = await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'LUQ');
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Luqaimat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  kabsa  ');
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsOneWidget);

    // Ingredient names are searched too: Basmati rice is in the Kabsa.
    await tester.enterText(find.byType(TextField), 'rice');
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dessert'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Luqaimat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'kabsa');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);

    // Tapping the selected chip again clears the category filter.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dessert'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Kabsa'), findsOneWidget);

    // When loading fails (no connection), search shows the error and a
    // retry button instead of "No results".
    app.recipes.simulateError = true;
    readProvider<RecipeProvider>(tester).loadRecipes();
    await tester.pumpAndSettle();
    expect(
      find.text('No internet connection. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(find.text('No results'), findsNothing);

    app.recipes.simulateError = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Kabsa'), findsOneWidget);
  });
}
