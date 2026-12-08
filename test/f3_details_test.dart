// F3 recipe details (S4) with servings scaling, and F5 save and like on S4.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:sufrah/providers/locale_provider.dart';
import 'package:sufrah/providers/recipe_provider.dart';
import 'package:sufrah/widgets/recipe_card.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('F2 + F3: feed opens recipe details and servings scale', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');

    expect(find.byType(RecipeCard), findsNWidgets(2));
    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('Main dish'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('• 1.5 kg Chicken'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    expect(find.text('• 1.9 kg Chicken'), findsOneWidget);
    expect(find.text('• 3.8 cups Basmati rice'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();
    }
    expect(find.text('• 0.4 kg Chicken'), findsOneWidget);
    final minus = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.remove),
    );
    expect(minus.onPressed, isNull, reason: 'servings cannot go below 1');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);

    // An unknown id shows a message instead of crashing.
    tester.element(find.byType(Scaffold).first).push('/recipe/missing');
    await tester.pumpAndSettle();
    expect(find.text('Recipe not found'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // An empty feed offers a button that opens the Create tab.
    final provider = tester
        .element(find.byType(RecipeCard).first)
        .read<RecipeProvider>();
    provider.recipes = [];
    provider.status = LoadStatus.empty;
    provider.notifyListeners();
    await tester.pump();
    expect(find.text('No recipes yet'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Create recipe'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Create recipe'), findsOneWidget);
  });

  testWidgets('F5 on S4: like and save change S4 and the feed together', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();
    expect(likeCount(tester), '0');
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);

    await tester.tap(find.byTooltip('Like'));
    await tester.pump(); // shown at once, before the service answers
    expect(likeCount(tester), '1');
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    await tester.tap(find.byTooltip('Save'));
    await tester.pump(const Duration(seconds: 1)); // the fake service's delay
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
    expect(find.byTooltip('Unlike'), findsOneWidget);

    // One shared state: the card on the feed has the same new counts.
    await tester.pageBack();
    await tester.pumpAndSettle();
    final card = tester.widget<RecipeCard>(
      find.widgetWithText(RecipeCard, 'Chicken Kabsa'),
    );
    expect(card.recipe.likeCount, 1);
    expect(card.recipe.saveCount, 1);

    // Tapping again takes both back.
    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Unlike'));
    await tester.tap(find.byTooltip('Remove from saved'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(likeCount(tester), '0');
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
  });

  testWidgets('F5 on S4: a like that fails is undone with a message', (
    tester,
  ) async {
    final app = await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();

    app.recipes.simulateError = true;
    await tester.tap(find.byTooltip('Like'));
    await tester.pump();
    expect(likeCount(tester), '1');
    await tester.pump(const Duration(seconds: 1)); // the fake fails now
    await tester.pumpAndSettle();
    expect(likeCount(tester), '0');
    expect(find.byTooltip('Like'), findsOneWidget);
    expect(
      find.text('No internet connection. Check your connection and try again.'),
      findsOneWidget,
    );
    await waitForSnackBars(tester);
  });

  testWidgets('S4 fits a small phone with 1.3x text', (tester) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();
    // Scroll to the last step so every row is laid out. An overflow would
    // fail the test.
    await tester.scrollUntilVisible(
      find.text('Add the rice and cook on low heat for 30 minutes.'),
      200,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('S4 in Arabic keeps English recipe text in reading order', (
    tester,
  ) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    readProvider<LocaleProvider>(tester).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chicken Kabsa'));
    await tester.pumpAndSettle();

    final ingredient = tester.widget<Text>(find.text('• 1.5 kg Chicken'));
    expect(ingredient.textDirection, TextDirection.ltr);
    final title = tester.widget<Text>(find.text('Chicken Kabsa'));
    expect(title.textDirection, TextDirection.ltr);
  });
}

String? likeCount(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('likeCount'))).data;
}
