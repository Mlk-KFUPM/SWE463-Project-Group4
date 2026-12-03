/// The kinds of failure the app shows a message for.
/// The services turn Firebase errors into one of these, so the providers
/// and screens never depend on Firebase types.
enum AppError {
  network,
  permissionDenied,
  wrongCredentials,
  emailInUse,
  weakPassword,
  tooManyRequests,
  unknown,
}

/// Thrown by the services. Screens show it with errorMessage() from
/// lib/utils/error_messages.dart.
class AppException implements Exception {
  const AppException(this.error);

  final AppError error;

  @override
  String toString() => 'AppException: ${error.name}';
}
