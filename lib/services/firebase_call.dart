import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// How long the user waits for sign in, sign up or publishing before we
/// show the connection message instead of a spinner that never stops.
const waitLimit = Duration(seconds: 15);

/// Runs one Firebase call and turns any Firebase error into an AppException.
/// With [timeout], a call that takes longer throws AppError.network.
Future<T> firebaseCall<T>(
  Future<T> Function() call, {
  Duration? timeout,
}) async {
  try {
    final result = call();
    return await (timeout == null ? result : result.timeout(timeout));
  } on TimeoutException {
    throw const AppException(AppError.network);
  } on FirebaseAuthException catch (e) {
    throw AppException(_authError(e.code));
  } on FirebaseException catch (e) {
    throw AppException(_dataError(e.code));
  }
}

/// Firebase Authentication error codes.
AppError _authError(String code) {
  return switch (code) {
    'invalid-credential' ||
    'invalid-email' ||
    'wrong-password' ||
    'user-not-found' ||
    'user-disabled' => AppError.wrongCredentials,
    'email-already-in-use' => AppError.emailInUse,
    'weak-password' => AppError.weakPassword,
    'too-many-requests' => AppError.tooManyRequests,
    'network-request-failed' => AppError.network,
    _ => AppError.unknown,
  };
}

/// Cloud Firestore and Firebase Storage error codes.
AppError _dataError(String code) {
  return switch (code) {
    'unavailable' ||
    'deadline-exceeded' ||
    'retry-limit-exceeded' => AppError.network,
    'permission-denied' ||
    'unauthenticated' ||
    'unauthorized' => AppError.permissionDenied,
    _ => AppError.unknown,
  };
}
