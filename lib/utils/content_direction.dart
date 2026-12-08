import 'package:flutter/widgets.dart';

// The first letter decides: Arabic (and other right-to-left scripts) or Latin.
final _firstLetter = RegExp(
  '([\u0590-\u08FF\uFB1D-\uFDFF\uFE70-\uFEFF])|([A-Za-z\u00C0-\u024F])',
);

/// The direction of text a user wrote, so an English recipe reads in the
/// right order in the Arabic app, and an Arabic one in the English app.
/// Returns null (use the app's direction) when there are no letters.
TextDirection? contentDirection(String text) {
  final match = _firstLetter.firstMatch(text);
  if (match == null) return null;
  return match.group(1) != null ? TextDirection.rtl : TextDirection.ltr;
}
