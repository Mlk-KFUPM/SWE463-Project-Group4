import '../models/app_user.dart';

/// Sign-in operations used by AuthProvider.
/// FirebaseAuthService is the real one; the tests use FakeAuthService.
/// Every failure is thrown as an AppException.
abstract class AuthService {
  /// The signed-in user, or null when signed out. It starts with the saved
  /// session, so the user stays signed in after restarting the app.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user's email. It is not stored in Firestore (see AppUser).
  String? get currentEmail;

  Future<AppUser> signIn(String email, String password);

  /// Creates the account and its users/{uid} document.
  Future<AppUser> signUp(String name, String email, String password);

  Future<void> signOut();
}
