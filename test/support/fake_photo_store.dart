import 'dart:io';

import 'package:field_sync/shared/data/services/photo_store.dart';

/// Keeps names only; real file access does not run inside widget tests.
class FakePhotoStore implements PhotoStore {
  PhotoFailureReason? failure;
  final List<PhotoSource> sources = [];
  final List<String> deleted = [];
  int _count = 0;

  @override
  Future<String?> add(PhotoSource source) async {
    sources.add(source);
    final reason = failure;
    if (reason != null) throw PhotoFailure(reason);
    return 'photo_${++_count}.jpg';
  }

  /// What was taken while the app was closed.
  List<String> lost = [];

  @override
  Future<List<String>> recoverLost() async {
    final names = lost;
    lost = [];
    return names;
  }

  @override
  Future<void> delete(String name) async => deleted.add(name);

  bool deletedAll = false;

  @override
  Future<void> deleteAll() async => deletedAll = true;

  @override
  Future<Directory> directory() async => Directory('/no-such-folder');
}
