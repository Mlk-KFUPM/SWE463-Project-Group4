// F2 Discover feed and search, and F5 save and like on the recipe cards.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/providers/locale_provider.dart';
import 'package:sufrah/providers/recipe_provider.dart';
import 'package:sufrah/widgets/recipe_card.dart';

import 'helpers/test_app.dart';

const kabsa = 'Chicken Kabsa';
const networkError =
    'No internet connection. Check your connection and try again.';

/// Finds [what] inside the card of the recipe called [title].
Finder inCard(String title, Finder what) {
  return find.descendant(
    of: find.widgetWithText(RecipeCard, title),
    matching: what,
  );
}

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
    expect(find.text(networkError), findsOneWidget);
    expect(find.text('No results'), findsNothing);

    app.recipes.simulateError = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Kabsa'), findsOneWidget);
  });

  testWidgets('F2 search: difficulty and prep time chips', (tester) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Easy'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Luqaimat'), findsOneWidget);

    // The filters work together: there is no easy main dish.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Main dish'));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);

    // Tapping the selected chips again clears them.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Main dish'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Easy'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsNWidgets(2));

    // Luqaimat takes 45 minutes and the Kabsa 90.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Up to 60 min'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsOneWidget);
    expect(find.text('Luqaimat'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Up to 30 min'));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Up to 30 min'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeCard), findsNWidgets(2));
  });

  testWidgets('F5 on S2: like and save on a card reach S4 and the Saved tab', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    expect(inCard(kabsa, find.text('0')), findsOneWidget);

    await tester.tap(inCard(kabsa, find.byTooltip('Like')));
    await tester.pump(); // shown at once, before the service answers
    expect(inCard(kabsa, find.byIcon(Icons.favorite)), findsOneWidget);
    expect(inCard(kabsa, find.text('1')), findsOneWidget);
    // Only that card changes.
    expect(
      inCard('Luqaimat', find.byIcon(Icons.favorite_border)),
      findsOneWidget,
    );

    await tester.tap(inCard(kabsa, find.byTooltip('Save')));
    await tester.pump(const Duration(seconds: 1)); // the fake service's delay
    await tester.pumpAndSettle();
    expect(inCard(kabsa, find.byIcon(Icons.bookmark)), findsOneWidget);

    // One shared state: S4 already shows the recipe as liked and saved.
    await tester.tap(find.text(kabsa));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Unlike'), findsOneWidget);
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // The Saved tab lists it, and unsaving on its card removes it.
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text(kabsa), findsOneWidget);
    await tester.tap(inCard(kabsa, find.byTooltip('Remove from saved')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('No saved recipes yet'), findsOneWidget);
  });

  testWidgets('F5 on S2: a like that fails is undone with a message', (
    tester,
  ) async {
    final app = await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');

    app.recipes.simulateError = true;
    await tester.tap(inCard(kabsa, find.byTooltip('Like')));
    await tester.pump();
    expect(inCard(kabsa, find.text('1')), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // the fake fails now
    await tester.pumpAndSettle();
    expect(inCard(kabsa, find.text('0')), findsOneWidget);
    expect(inCard(kabsa, find.byIcon(Icons.favorite_border)), findsOneWidget);
    expect(find.text(networkError), findsOneWidget);
    await waitForSnackBars(tester);
  });

  testWidgets('S2 and S3 fit a small phone with 1.3x text, in Arabic too', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // An overflow on a screen would fail the test.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(tab('Search'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    readProvider<LocaleProvider>(tester).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'بحث'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'حلويات'), findsOneWidget);
    expect(find.text('بواسطة Test User'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.tap(tab('اكتشف'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'اكتشف'), findsOneWidget);
    expect(find.text('بواسطة Test User'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
