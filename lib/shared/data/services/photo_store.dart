import 'dart:io';

import 'package:field_sync/core/utils/app_utils.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

enum PhotoSource { camera, gallery }

enum PhotoFailureReason {
  cameraDenied,
  galleryDenied,
  unsupported,
  unavailable,
}

class PhotoFailure implements Exception {
  const PhotoFailure(this.reason);

  final PhotoFailureReason reason;
}

/// The app's own copies of observation photos, referred to by file name.
///
/// Names are stored rather than paths, because iOS can move the app's folder
/// when it is updated.
abstract class PhotoStore {
  /// Takes or chooses a photo and returns its name, or null if the user
  /// backed out. Throws [PhotoFailure].
  Future<String?> add(PhotoSource source);

  /// Photos taken or chosen while Android had closed the app to save memory,
  /// which [add] therefore never returned.
  Future<List<String>> recoverLost();

  Future<void> delete(String name);

  Future<void> deleteAll();

  Future<Directory> directory();
}

class DevicePhotoStore implements PhotoStore {
  DevicePhotoStore({
    ImagePicker? picker,
    Future<Directory> Function()? documentsDirectory,
  }) : _picker = picker ?? ImagePicker(),
       _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory;

  /// Enough to read detail in the field without filling the device.
  static const double _maxSide = 2048;
  static const int _quality = 85;

  final ImagePicker _picker;
  final Future<Directory> Function() _documentsDirectory;

  @override
  Future<Directory> directory() async {
    final documents = await _documentsDirectory();
    return Directory('${documents.path}/photos').create(recursive: true);
  }

  @override
  Future<String?> add(PhotoSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: _maxSide,
        maxHeight: _maxSide,
        imageQuality: _quality,
        // Full metadata would need access to the whole photo library on iOS.
        requestFullMetadata: false,
      );
      return picked == null ? null : await _keep(picked);
    } on PlatformException catch (error) {
      throw PhotoFailure(switch (error.code) {
        'camera_access_denied' => PhotoFailureReason.cameraDenied,
        'photo_access_denied' => PhotoFailureReason.galleryDenied,
        _ => PhotoFailureReason.unavailable,
      });
    } on FileSystemException {
      throw const PhotoFailure(PhotoFailureReason.unavailable);
    }
  }

  @override
  Future<List<String>> recoverLost() async {
    // Only Android closes the app behind the camera.
    if (!Platform.isAndroid) return const [];
    final names = <String>[];
    try {
      final lost = await _picker.retrieveLostData();
      for (final file in lost.files ?? const <XFile>[]) {
        names.add(await _keep(file));
      }
    } on PlatformException {
      // Nothing can be recovered; the user can take the photo again.
    } on FileSystemException {
      // The same.
    } on PhotoFailure {
      // The same.
    }
    return names;
  }

  /// Copies [picked] into the app's folder and returns its new name.
  Future<String> _keep(XFile picked) async {
    // Named by what the file is, not what it was called: the server takes
    // only these two.
    final extension = _extensionFor(await picked.readAsBytes());
    if (extension == null) {
      throw const PhotoFailure(PhotoFailureReason.unsupported);
    }
    final folder = await directory();
    final name = '${AppUtils.generateId()}$extension';
    await picked.saveTo('${folder.path}/$name');
    return name;
  }

  @override
  Future<void> delete(String name) async {
    try {
      final folder = await directory();
      await File('${folder.path}/$name').delete();
    } on FileSystemException {
      // Already gone, or cannot be removed: nothing the user can do about it.
    }
  }

  @override
  Future<void> deleteAll() async {
    final folder = await directory();
    await folder.delete(recursive: true);
  }

  String? _extensionFor(List<int> bytes) {
    bool startsWith(List<int> signature) =>
        bytes.length >= signature.length &&
        Iterable<int>.generate(
          signature.length,
        ).every((i) => bytes[i] == signature[i]);

    if (startsWith(const [0xff, 0xd8, 0xff])) return '.jpg';
    if (startsWith(const [0x89, 0x50, 0x4e, 0x47])) return '.png';
    return null;
  }
}
