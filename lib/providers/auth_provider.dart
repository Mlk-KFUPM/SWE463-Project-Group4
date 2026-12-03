import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/app_exception.dart';
import '../services/auth_service.dart';

/// Shared sign-in state used by S1, S5, S6 and the router.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _subscription = _service.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _service;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? user;
  String? email;
  bool isLoading = false;
  AppError? error;

  /// False until Firebase tells us whether a session was saved.
  /// Until then the router shows the splash screen.
  bool isInitialized = false;

  bool get isSignedIn => user != null;

  Future<void> signIn(String email, String password) async {
    await _run(email, () => _service.signIn(email, password));
  }

  Future<void> signUp(String name, String email, String password) async {
    await _run(email, () => _service.signUp(name, email, password));
  }

  Future<void> signOut() async {
    await _service.signOut();
    user = null;
    email = null;
    notifyListeners();
  }

  void _onAuthChanged(AppUser? account) {
    // signIn, signUp and signOut set the user themselves. Here we only take
    // the saved session when the app starts, or a change made elsewhere.
    if (!isLoading && account?.id != user?.id) {
      user = account;
      email = account == null ? null : _service.currentEmail;
    }
    isInitialized = true;
    notifyListeners();
  }

  Future<void> _run(String email, Future<AppUser> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      user = await action();
      this.email = email;
    } catch (e) {
      error = e is AppException ? e.error : AppError.unknown;
    }
    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
