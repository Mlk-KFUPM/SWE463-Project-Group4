// F4 create and publish a recipe (S5): three steps, preview, publish.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/models/recipe.dart';
import 'package:sufrah/providers/locale_provider.dart';
import 'package:sufrah/widgets/recipe_card.dart';

import 'helpers/test_app.dart';

Future<TestApp> openCreate(WidgetTester tester) async {
  final app = await startApp(tester, savedSession: 'test@sufrah.app');
  await tester.tap(tab('Create'));
  await tester.pumpAndSettle();
  return app;
}

Future<void> press(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

String typed(WidgetTester tester, String label) {
  return tester.widget<TextFormField>(field(label)).controller!.text;
}

Future<void> fillBasicInfo(WidgetTester tester) async {
  await tester.enterText(field('Title'), 'Mint Tea');
  await tester.tap(find.byType(DropdownButtonFormField<RecipeCategory>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Drink').last);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ChoiceChip, 'Easy'));
  await tester.enterText(field('Prep time (min)'), '10');
  await tester.enterText(field('Servings'), '2');
  await tester.pumpAndSettle();
}

Future<void> fillIngredient(WidgetTester tester) async {
  await tester.enterText(field('Qty'), '3');
  await tester.enterText(field('Unit'), 'cups');
  await tester.enterText(field('Ingredient'), 'Water');
  await tester.pumpAndSettle();
}

Future<void> goToPreview(WidgetTester tester) async {
  await fillBasicInfo(tester);
  await press(tester, 'Next');
  await fillIngredient(tester);
  await press(tester, 'Next');
  await tester.enterText(field('Instructions'), 'Boil water with mint.');
  await press(tester, 'Preview');
}

void main() {
  testWidgets('F4 Next on an empty step shows the errors and stays', (
    tester,
  ) async {
    await openCreate(tester);
    expect(find.text('Step 1 of 3 · Basic information'), findsOneWidget);

    await press(tester, 'Next');
    expect(find.text('Title must be at least 3 characters'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.text('Choose a difficulty'), findsOneWidget);
    expect(find.text('Enter a whole number'), findsNWidgets(2));
    expect(find.text('Step 1 of 3 · Basic information'), findsOneWidget);

    // Each error goes away as soon as its field is fixed.
    await tester.enterText(field('Title'), 'Mint Tea');
    await tester.pump();
    expect(find.text('Title must be at least 3 characters'), findsNothing);
    expect(find.text('Choose a category'), findsOneWidget);

    await fillBasicInfo(tester);
    await press(tester, 'Next');
    expect(find.text('Step 2 of 3 · Ingredients'), findsOneWidget);

    await press(tester, 'Next');
    expect(find.text('Enter a number above 0'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Step 2 of 3 · Ingredients'), findsOneWidget);

    // With no ingredient rows at all, Next asks for one.
    await tester.tap(find.byTooltip('Remove ingredient'));
    await tester.pumpAndSettle();
    await press(tester, 'Next');
    expect(find.text('Add at least one ingredient.'), findsOneWidget);
    expect(find.text('Step 2 of 3 · Ingredients'), findsOneWidget);
    await waitForSnackBars(tester);
  });

  testWidgets('F4 Back keeps every value', (tester) async {
    await openCreate(tester);
    await fillBasicInfo(tester);
    await press(tester, 'Next');
    await fillIngredient(tester);

    await press(tester, 'Back');
    expect(find.text('Step 1 of 3 · Basic information'), findsOneWidget);
    expect(typed(tester, 'Title'), 'Mint Tea');
    expect(typed(tester, 'Servings'), '2');
    expect(find.text('Drink'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Easy'))
          .selected,
      isTrue,
    );

    await press(tester, 'Next');
    expect(typed(tester, 'Qty'), '3');
    expect(typed(tester, 'Ingredient'), 'Water');
  });

  testWidgets('F4 the preview shows what was typed', (tester) async {
    await openCreate(tester);
    await goToPreview(tester);

    expect(find.widgetWithText(AppBar, 'Preview'), findsOneWidget);
    expect(find.text('Mint Tea'), findsOneWidget);
    expect(find.text('Drink · 10 min · Easy · Serves 2'), findsOneWidget);
    expect(find.text('3 cups  Water'), findsOneWidget);
    expect(find.text('Boil water with mint.'), findsOneWidget);

    // Back to the last step, with the text still there.
    await press(tester, 'Back');
    expect(find.text('Step 3 of 3 · Steps'), findsOneWidget);
    expect(typed(tester, 'Instructions'), 'Boil water with mint.');
  });

  testWidgets('F4 publishing puts the recipe first in the feed', (
    tester,
  ) async {
    await openCreate(tester);
    await goToPreview(tester);
    await press(tester, 'Publish');

    expect(find.text('Recipe published'), findsOneWidget);
    expect(
      find.text('Mint Tea is now visible to the community.'),
      findsOneWidget,
    );

    // View recipe opens S4, and Back returns to the success view.
    await press(tester, 'View recipe');
    expect(find.text('• 3 cups Water'), findsOneWidget);
    expect(find.text('Boil water with mint.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Recipe published'), findsOneWidget);

    // First in the feed, with the signed-in author.
    await tester.tap(tab('Discover'));
    await tester.pumpAndSettle();
    final cards = tester.widgetList<RecipeCard>(find.byType(RecipeCard));
    expect(cards.length, 3);
    expect(cards.first.recipe.title, 'Mint Tea');
    expect(cards.first.recipe.authorName, 'Test User');
    expect(cards.first.recipe.authorId, 'u1');

    // Create another starts an empty form.
    await tester.tap(tab('Create'));
    await tester.pumpAndSettle();
    await press(tester, 'Create another');
    expect(find.text('Step 1 of 3 · Basic information'), findsOneWidget);
    expect(typed(tester, 'Title'), isEmpty);
  });

  testWidgets('F4 photo links are checked, previewed and saved', (
    tester,
  ) async {
    const cover = 'https://example.com/tea.jpg';
    const stepPhoto = 'https://example.com/boil.jpg';
    await openCreate(tester);
    await fillBasicInfo(tester);

    await tester.enterText(field('Cover photo link (optional)'), 'tea.jpg');
    await press(tester, 'Next');
    expect(
      find.text('Enter a full link starting with https://'),
      findsOneWidget,
    );
    expect(find.text('Step 1 of 3 · Basic information'), findsOneWidget);

    await tester.enterText(field('Cover photo link (optional)'), cover);
    await press(tester, 'Next');
    await fillIngredient(tester);
    await press(tester, 'Next');
    await tester.enterText(field('Instructions'), 'Boil water with mint.');
    await tester.enterText(field('Photo link (optional)'), stepPhoto);
    await press(tester, 'Preview');
    expect(find.byType(Image), findsNWidgets(2));

    await press(tester, 'Publish');
    await tester.tap(tab('Discover'));
    await tester.pumpAndSettle();
    final saved = tester
        .widgetList<RecipeCard>(find.byType(RecipeCard))
        .first
        .recipe;
    expect(saved.coverImageUrl, cover);
    expect(saved.steps.single.photoUrl, stepPhoto);
  });

  testWidgets('F4 a failing publish keeps the form and shows the message', (
    tester,
  ) async {
    final app = await openCreate(tester);
    await goToPreview(tester);

    app.recipes.simulateError = true;
    await press(tester, 'Publish');
    expect(
      find.text(
        'Could not publish the recipe. '
        'No internet connection. Check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(AppBar, 'Preview'), findsOneWidget);
    expect(find.text('Mint Tea'), findsOneWidget);
    await waitForSnackBars(tester);

    // Trying again works, and saves only one recipe.
    app.recipes.simulateError = false;
    await press(tester, 'Publish');
    expect(find.text('Recipe published'), findsOneWidget);
    await tester.tap(tab('Discover'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsNWidgets(3));
  });

  testWidgets('F4 errors on screen change language with the app', (
    tester,
  ) async {
    await openCreate(tester);
    await press(tester, 'Next');
    expect(find.text('Title must be at least 3 characters'), findsOneWidget);

    readProvider<LocaleProvider>(tester).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('Title must be at least 3 characters'), findsNothing);
    expect(find.text('يجب أن يتكون الاسم من 3 أحرف على الأقل'), findsOneWidget);
    expect(find.text('اختر التصنيف'), findsOneWidget);
    expect(find.text('أدخل عددًا صحيحًا'), findsNWidgets(2));
  });
}
