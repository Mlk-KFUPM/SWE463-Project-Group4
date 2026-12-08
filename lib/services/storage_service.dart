import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import 'firebase_call.dart';

/// Recipe photo uploads used by RecipeProvider.publishRecipe.
/// FirebaseStorageService is the real one; the tests use FakeStorageService.
/// Every failure is thrown as an AppException.
abstract class StorageService {
  /// Uploads one photo to recipes/{recipeId}/{fileName} and returns its
  /// download link.
  Future<String> uploadRecipePhoto(
    String recipeId,
    String fileName,
    Uint8List bytes,
  );
}

/// StorageService on Firebase Storage.
class FirebaseStorageService implements StorageService {
  /// A photo can take longer than the 15 seconds of the other calls on a
  /// slow connection, so uploads get a longer limit.
  static const uploadLimit = Duration(seconds: 60);

  // A getter, so creating this class does not need Firebase (the tests
  // create RecipeProvider without Firebase and never upload).
  FirebaseStorage get _storage => FirebaseStorage.instance;

  @override
  Future<String> uploadRecipePhoto(
    String recipeId,
    String fileName,
    Uint8List bytes,
  ) {
    return firebaseCall(() async {
      final ref = _storage.ref('recipes/$recipeId/$fileName');
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return ref.getDownloadURL();
    }, timeout: uploadLimit);
  }
}
