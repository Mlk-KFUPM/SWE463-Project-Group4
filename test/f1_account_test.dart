// F1 account: sign in, sign up, the sign-in redirect, profile and sign out.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sufrah/providers/auth_provider.dart';

import 'helpers/test_app.dart';

/// Opens the settings sheet on S6, where the email and Sign out are.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('F1 sign in: validation, wrong password and redirect', (
    tester,
  ) async {
    await startApp(tester);
    final auth = readProvider<AuthProvider>(tester);
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);

    // After a failed submit, errors update while the user types.
    await tester.enterText(field('Email'), 'not-an-email');
    await tester.pump();
    expect(find.text('Email is required'), findsNothing);
    expect(find.text('Enter a valid email'), findsOneWidget);
    // An @ and a dot are not enough on their own.
    for (final bad in ['sara.mail@com', 'sara@mail', 'sara@@mail.com']) {
      await tester.enterText(field('Email'), bad);
      await tester.pump();
      expect(find.text('Enter a valid email'), findsOneWidget, reason: bad);
    }
    await tester.enterText(field('Email'), 'sara@mail.com');
    await tester.pump();
    expect(find.text('Enter a valid email'), findsNothing);
    await tester.enterText(field('Email'), 'not-an-email');
    await tester.enterText(field('Password'), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // The eye icon shows and hides the password.
    bool passwordHidden() => tester
        .widget<TextField>(
          find.descendant(
            of: field('Password'),
            matching: find.byType(TextField),
          ),
        )
        .obscureText;
    expect(passwordHidden(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    expect(passwordHidden(), isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(passwordHidden(), isTrue);

    // Switching to sign up while errors show keeps each error on its field.
    await tester.tap(find.text('No account? Sign up'));
    await tester.pumpAndSettle();
    Finder errorUnder(String label, String error) =>
        find.descendant(of: field(label), matching: find.text(error));
    expect(errorUnder('Name', 'Enter a valid email'), findsNothing);
    expect(errorUnder('Email', 'Enter a valid email'), findsOneWidget);
    expect(
      errorUnder('Password', 'Password must be at least 6 characters'),
      findsOneWidget,
    );
    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pumpAndSettle();

    await signIn(tester, 'test@sufrah.app', 'wrongpass');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(auth.isSignedIn, isFalse);
    await waitForSnackBars(tester);

    // Signed-out users are sent back to sign in.
    final context = tester.element(find.byType(Scaffold).first);
    context.go('/feed');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);
    context.go('/recipe/r1');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);

    await signIn(tester, 'test@sufrah.app', 'test1234');
    expect(auth.isSignedIn, isTrue);
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);
  });

  testWidgets('F1 profile: sign out, sign up and duplicate email', (
    tester,
  ) async {
    await startApp(tester);
    await signIn(tester, 'test@sufrah.app', 'test1234');

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('2 recipes'), findsOneWidget);

    await openSettings(tester);
    expect(find.text('test@sufrah.app'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);

    await tester.tap(find.text('No account? Sign up'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(field('Name'), 'sara');
    await tester.enterText(field('Email'), 'sara@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('sara'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    expect(find.text('0 recipes'), findsOneWidget);
    expect(find.text('You have not published a recipe yet'), findsOneWidget);

    await openSettings(tester);
    expect(find.text('sara@example.com'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No account? Sign up'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Name'), 'sara');
    await tester.enterText(field('Email'), 'sara@example.com');
    await tester.enterText(field('Password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign up'));
    await tester.pumpAndSettle();
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
    await waitForSnackBars(tester);

    // The new account can sign back in.
    await tester.tap(find.text('Already have an account? Sign in'));
    await tester.pumpAndSettle();
    await signIn(tester, 'sara@example.com', 'secret1');
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);
  });

  testWidgets('F1 a saved session opens the feed without signing in', (
    tester,
  ) async {
    // Like restarting the app while signed in.
    await startApp(tester, savedSession: 'test@sufrah.app');

    expect(find.widgetWithText(AppBar, 'Sign in'), findsNothing);
    expect(find.widgetWithText(AppBar, 'Discover'), findsOneWidget);
    expect(find.text('Chicken Kabsa'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Test User'), findsOneWidget);
    await openSettings(tester);
    expect(find.text('test@sufrah.app'), findsOneWidget);
  });
}
