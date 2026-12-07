import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../services/app_exception.dart';

/// The message shown for each AppError, in the app's language.
String errorMessage(BuildContext context, AppError error) {
  final l10n = AppLocalizations.of(context);
  return switch (error) {
    AppError.network => l10n.errorNetwork,
    AppError.permissionDenied => l10n.errorPermissionDenied,
    AppError.wrongCredentials => l10n.errorWrongCredentials,
    AppError.emailInUse => l10n.errorEmailInUse,
    AppError.weakPassword => l10n.errorWeakPassword,
    AppError.tooManyRequests => l10n.errorTooManyRequests,
    AppError.unknown => l10n.errorUnknown,
  };
}
