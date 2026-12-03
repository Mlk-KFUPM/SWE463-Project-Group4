// Shared setup for the widget tests: they run the real app (router,
// providers and screens) on the fake services, so no Firebase is needed.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sufrah/main.dart';

import '../fakes/fake_auth_service.dart';
import '../fakes/fake_recipe_service.dart';

/// The fake services behind the app that [startApp] started.
class TestApp {
  TestApp(this.auth, this.recipes);

  final FakeAuthService auth;
  final FakeRecipeService recipes;
}

/// Builds the app the same way main() does, with fake services.
/// [savedSession] starts it already signed in with that email.
Future<TestApp> startApp(WidgetTester tester, {String? savedSession}) async {
  // A tall screen so the whole create form fits without scrolling.
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});

  final app = TestApp(
    FakeAuthService(savedSession: savedSession),
    FakeRecipeService(),
  );
  await tester.pumpWidget(
    SufrahApp(authService: app.auth, recipeService: app.recipes),
  );
  await tester.pumpAndSettle();
  return app;
}

/// Reads a provider (AuthProvider or RecipeProvider) from the running app.
T readProvider<T>(WidgetTester tester) {
  return tester.element(find.byType(Scaffold).first).read<T>();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Finder tab(String label) => find.widgetWithText(NavigationDestination, label);

Future<void> signIn(WidgetTester tester, String email, String password) async {
  await tester.enterText(field('Email'), email);
  await tester.enterText(field('Password'), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

/// Lets any open SnackBar time out so no timers are left running.
Future<void> waitForSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}
