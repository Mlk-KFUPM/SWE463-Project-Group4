// F4 create and publish a recipe (S5).
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/models/recipe.dart';
import 'package:sufrah/widgets/recipe_card.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('F4 create: validation, publish, then find it everywhere', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    await tester.tap(tab('Create'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Publish'));
    await tester.pumpAndSettle();
    expect(find.text('Title must be at least 3 characters'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Choose a difficulty'), findsOneWidget);

    // Each error goes away as soon as its field is fixed.
    await tester.enterText(field('Title'), 'Mint Tea');
    await tester.pump();
    expect(find.text('Title must be at least 3 characters'), findsNothing);
    await tester.tap(find.byType(DropdownButtonFormField<RecipeCategory>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drink').last);
    await tester.pumpAndSettle();
    expect(find.text('Choose a category'), findsNothing);
    expect(find.text('Choose a difficulty'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<Difficulty>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Easy').last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Prep time (minutes)'), '10');
    await tester.enterText(field('Servings'), '2');
    await tester.enterText(field('Qty'), '3');
    await tester.enterText(field('Unit'), 'cups');
    await tester.enterText(field('Name'), 'Water');
    await tester.enterText(field('Step 1'), 'Boil water with mint.');
    await tester.tap(find.widgetWithText(FilledButton, 'Publish'));
    await tester.pumpAndSettle();

    // Back on the feed with the new recipe first.
    expect(find.text('Recipe published'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);
    final cards = tester.widgetList<RecipeCard>(find.byType(RecipeCard));
    expect(cards.length, 3);
    expect(cards.first.recipe.title, 'Mint Tea');
    expect(cards.first.recipe.authorName, 'Test User');
    expect(cards.first.recipe.authorId, 'u1');
    await waitForSnackBars(tester);

    await tester.tap(find.text('Mint Tea'));
    await tester.pumpAndSettle();
    expect(find.text('• 3 cups Water'), findsOneWidget);
    expect(find.text('Boil water with mint.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('• 4.5 cups Water'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Drink'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Mint Tea'), findsOneWidget);

    // The form is empty again for the next recipe.
    await tester.tap(tab('Create'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(field('Title')).controller!.text,
      isEmpty,
    );
  });
}
