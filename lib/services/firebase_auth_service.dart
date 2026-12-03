import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'auth_service.dart';
import 'firebase_call.dart';

/// AuthService on Firebase Authentication (email and password).
class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map(
      (user) => user == null ? null : _toAppUser(user),
    );
  }

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<AppUser> signIn(String email, String password) {
    return firebaseCall(() async {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _toAppUser(result.user!);
    }, timeout: waitLimit);
  }

  @override
  Future<AppUser> signUp(String name, String email, String password) {
    return firebaseCall(() async {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // The name is also kept in Firebase Auth, so it is known after a
      // restart without reading Firestore (this also works offline).
      await result.user!.updateDisplayName(name);
      final user = AppUser(
        id: result.user!.uid,
        name: name,
        createdAt: DateTime.now(),
      );
      // Other users read this document, for example for author names.
      await _db.collection('users').doc(user.id).set(user.toMap());
      return user;
    }, timeout: waitLimit);
  }

  @override
  Future<void> signOut() => firebaseCall(_auth.signOut);

  AppUser _toAppUser(User user) {
    return AppUser(
      id: user.uid,
      name: user.displayName ?? '',
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }
}
