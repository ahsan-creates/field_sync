import 'dart:io';

import 'package:field_sync/shared/data/services/photo_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _FakePicker extends ImagePicker {
  XFile? file;
  String? errorCode;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final code = errorCode;
    if (code != null) throw PlatformException(code: code);
    return file;
  }
}

void main() {
  late Directory temp;
  late _FakePicker picker;
  late DevicePhotoStore store;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('photo_store_test');
    picker = _FakePicker();
    store = DevicePhotoStore(
      picker: picker,
      documentsDirectory: () async => Directory('${temp.path}/documents'),
    );
  });

  tearDown(() => temp.deleteSync(recursive: true));

  XFile source() {
    final file = File('${temp.path}/picked.JPG')..writeAsBytesSync([1, 2, 3]);
    return XFile(file.path);
  }

  test('keeps its own copy and returns only the name', () async {
    picker.file = source();

    final name = await store.add(PhotoSource.camera);

    expect(name, endsWith('.jpg'));
    expect(name, isNot(contains('/')));
    final folder = await store.directory();
    expect(File('${folder.path}/$name').readAsBytesSync(), [1, 2, 3]);
  });

  test('backing out adds nothing', () async {
    expect(await store.add(PhotoSource.gallery), isNull);
  });

  test('reports a refused camera', () {
    picker.errorCode = 'camera_access_denied';

    expect(
      store.add(PhotoSource.camera),
      throwsA(
        isA<PhotoFailure>().having(
          (failure) => failure.reason,
          'reason',
          PhotoFailureReason.cameraDenied,
        ),
      ),
    );
  });

  test('delete removes the copy and ignores a missing one', () async {
    picker.file = source();
    final name = (await store.add(PhotoSource.camera))!;
    final folder = await store.directory();

    await store.delete(name);
    await store.delete(name);

    expect(File('${folder.path}/$name').existsSync(), isFalse);
  });
}
