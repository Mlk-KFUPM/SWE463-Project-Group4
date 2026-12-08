// The email check used on sign in and sign up.
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/utils/email.dart';

void main() {
  test('real email addresses pass', () {
    for (final email in [
      'test@sufrah.app',
      'sara.ali@kfupm.edu.sa',
      'first+tag@mail-server.com',
      ' demo@sufrah.app ',
    ]) {
      expect(isValidEmail(email), isTrue, reason: email);
    }
  });

  test('broken email addresses fail', () {
    for (final email in [
      '',
      'sara',
      'sara@mail',
      'sara.mail@com',
      'sara@@mail.com',
      '@mail.com',
      'sara@.com',
      'sara@mail.',
      'sara@mail.c',
      'sara@-mail.com',
      '.sara@mail.com',
      'sara.@mail.com',
      'sa..ra@mail.com',
      'sara ali@mail.com',
      'sara@mail.com1',
    ]) {
      expect(isValidEmail(email), isFalse, reason: email);
    }
  });
}
