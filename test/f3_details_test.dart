// F3 recipe details (S4) with servings scaling.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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

    expect(find.text('By Test User'), findsOneWidget);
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
}
