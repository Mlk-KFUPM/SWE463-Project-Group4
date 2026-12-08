import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

// Form checks shared by the S5 steps. Each returns the error text to show,
// or null when the value is fine.

String? requiredText(BuildContext context, String? value) {
  if (value == null || value.trim().isEmpty) {
    return AppLocalizations.of(context).createRequired;
  }
  return null;
}

String? positiveNumber(BuildContext context, String? value) {
  final number = double.tryParse(value?.trim() ?? '');
  if (number == null || number <= 0) {
    return AppLocalizations.of(context).createPositiveNumber;
  }
  return null;
}

String? positiveWholeNumber(BuildContext context, String? value) {
  if (int.tryParse(value?.trim() ?? '') == null) {
    return AppLocalizations.of(context).createWholeNumber;
  }
  return positiveNumber(context, value);
}

/// Photos are optional links, so an empty field is fine. Anything typed must
/// be a full http or https address.
String? optionalImageLink(BuildContext context, String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !(uri.scheme == 'http' || uri.scheme == 'https') ||
      uri.host.isEmpty) {
    return AppLocalizations.of(context).createBadLink;
  }
  return null;
}
