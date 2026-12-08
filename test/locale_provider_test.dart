// F6 language: the saved language and the Arabic right-to-left layout.
// Run with: flutter test

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sufrah/providers/locale_provider.dart';

import 'helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('English by default when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = LocaleProvider();
    await provider.load();
    expect(provider.locale, const Locale('en'));
  });

  test('setLocale(ar) is saved and loaded again', () async {
    SharedPreferences.setMockInitialValues({});
    await LocaleProvider().setLocale(const Locale('ar'));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('languageCode'), 'ar');

    // A new provider, like after restarting the app.
    final provider = LocaleProvider();
    await provider.load();
    expect(provider.locale, const Locale('ar'));
  });

  testWidgets('with Arabic the sign-in screen is Arabic and right-to-left', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.widgetWithText(AppBar, 'Sign in'), findsOneWidget);

    await readProvider<LocaleProvider>(tester).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'تسجيل الدخول'), findsOneWidget);
    expect(field('البريد الإلكتروني'), findsOneWidget);
    final screen = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(screen), TextDirection.rtl);
  });

  testWidgets('with Arabic the bottom navigation labels are translated', (
    tester,
  ) async {
    await startApp(tester, savedSession: 'test@sufrah.app');
    expect(tab('Discover'), findsOneWidget);

    await readProvider<LocaleProvider>(tester).setLocale(const Locale('ar'));
    await tester.pumpAndSettle();

    expect(tab('اكتشف'), findsOneWidget);
    expect(tab('حسابي'), findsOneWidget);
    final shell = tester.element(find.byType(NavigationBar));
    expect(Directionality.of(shell), TextDirection.rtl);
  });
}
