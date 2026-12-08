import 'package:sufrah/models/app_user.dart';
import 'package:sufrah/services/app_exception.dart';
import 'package:sufrah/services/auth_service.dart';

/// In-memory AuthService for the tests (the Phase 3 service).
/// It starts with one account: test@sufrah.app / test1234.
class FakeAuthService implements AuthService {
  /// [savedSession] is the email of an account that is already signed in,
  /// as if the app was restarted.
  FakeAuthService({
    String? savedSession,
    this.delay = const Duration(seconds: 1),
  }) : _email = savedSession;

  /// How long each call waits, like a network call.
  final Duration delay;

  final Map<String, String> _passwords = {'test@sufrah.app': 'test1234'};
  final Map<String, AppUser> _users = {
    'test@sufrah.app': AppUser(
      id: 'u1',
      name: 'Test User',
      createdAt: DateTime(2026, 11, 1),
    ),
  };
  String? _email;

  @override
  Stream<AppUser?> authStateChanges() {
    return Stream.value(_email == null ? null : _users[_email]);
  }

  @override
  String? get currentEmail => _email;

  @override
  Future<AppUser> signIn(String email, String password) async {
    await Future.delayed(delay);
    if (_passwords[email] != password) {
      throw const AppException(AppError.wrongCredentials);
    }
    _email = email;
    return _users[email]!;
  }

  @override
  Future<AppUser> signUp(String name, String email, String password) async {
    await Future.delayed(delay);
    if (_passwords.containsKey(email)) {
      throw const AppException(AppError.emailInUse);
    }
    final user = AppUser(
      id: 'u${_users.length + 1}',
      name: name,
      createdAt: DateTime.now(),
    );
    _passwords[email] = password;
    _users[email] = user;
    _email = email;
    return user;
  }

  @override
  Future<void> signOut() async {
    _email = null;
  }
}
