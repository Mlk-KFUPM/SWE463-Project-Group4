import 'dart:typed_data';

import 'package:sufrah/services/app_exception.dart';
import 'package:sufrah/services/storage_service.dart';

/// In-memory StorageService for the tests: remembers what was uploaded and
/// returns a made-up link for each file.
class FakeStorageService implements StorageService {
  /// Set to true to make every upload fail like a lost connection.
  bool simulateError = false;

  /// The paths uploaded so far, for example recipes/r3/cover.jpg.
  final List<String> uploaded = [];

  @override
  Future<String> uploadRecipePhoto(
    String recipeId,
    String fileName,
    Uint8List bytes,
  ) async {
    if (simulateError) throw const AppException(AppError.network);
    final path = 'recipes/$recipeId/$fileName';
    uploaded.add(path);
    return 'https://photos.test/$path';
  }
}
