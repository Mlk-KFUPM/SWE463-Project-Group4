import 'package:flutter/widgets.dart';

import '../services/app_exception.dart';

/// The message shown for each AppError, kept in one place.
/// [context] is for the Arabic translation (F6).
String errorMessage(BuildContext context, AppError error) {
  return switch (error) {
    AppError.network =>
      'No internet connection. Check your connection and try again.',
    AppError.permissionDenied => 'You do not have permission to do that.',
    AppError.wrongCredentials => 'Wrong email or password.',
    AppError.emailInUse => 'An account with this email already exists.',
    AppError.weakPassword =>
      'This password is too weak. Use at least 6 characters.',
    AppError.tooManyRequests =>
      'Too many attempts. Wait a moment and try again.',
    AppError.unknown => 'Something went wrong. Please try again.',
  };
}
