import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';

part 'photo_providers.g.dart';

@Riverpod(keepAlive: true)
PhotoStore photoStore(Ref ref) => DevicePhotoStore();

/// Where the photos named on observations are.
@Riverpod(keepAlive: true)
Future<Directory> photosDirectory(Ref ref) =>
    ref.watch(photoStoreProvider).directory();
