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

const jpeg = [0xff, 0xd8, 0xff, 0xe0, 1];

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
    final file = File('${temp.path}/picked.JPG')..writeAsBytesSync(jpeg);
    return XFile(file.path);
  }

  test('keeps its own copy and returns only the name', () async {
    picker.file = source();

    final name = await store.add(PhotoSource.camera);

    expect(name, endsWith('.jpg'));
    expect(name, isNot(contains('/')));
    final folder = await store.directory();
    expect(File('${folder.path}/$name').readAsBytesSync(), jpeg);
  });

  test('names a picture by what it is, not what it was called', () async {
    final file = File('${temp.path}/picked.webp')..writeAsBytesSync(jpeg);
    picker.file = XFile(file.path);

    expect(await store.add(PhotoSource.gallery), endsWith('.jpg'));
  });

  test('refuses a picture the server would not take', () {
    final file = File('${temp.path}/picked.jpg')..writeAsBytesSync([1, 2, 3]);
    picker.file = XFile(file.path);

    expect(store.add(PhotoSource.gallery), throwsA(isA<PhotoFailure>()));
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
