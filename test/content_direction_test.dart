// The direction of recipe text, taken from its first letter.
// Run with: flutter test

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufrah/utils/content_direction.dart';

void main() {
  test('English text is left to right, Arabic text is right to left', () {
    expect(contentDirection('kg Chicken'), TextDirection.ltr);
    expect(contentDirection('• 1.5 kg Chicken'), TextDirection.ltr);
    expect(contentDirection('كوب ماء'), TextDirection.rtl);
    expect(contentDirection('2 كوب water'), TextDirection.rtl);
  });

  test('text with no letters follows the app', () {
    expect(contentDirection(''), isNull);
    expect(contentDirection('3 • 4'), isNull);
  });
}
