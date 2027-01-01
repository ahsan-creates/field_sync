import 'dart:io';

import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

/// Shows the stored photo called [name].
class PhotoImage extends ConsumerWidget {
  const PhotoImage({
    super.key,
    required this.name,
    this.fit = BoxFit.cover,
    this.decodeWidth,
  });

  /// Enough for a thumbnail, at a fraction of the memory of the full photo.
  static const int thumbnailWidth = 400;

  final String name;
  final BoxFit fit;

  /// Null decodes at full size.
  final int? decodeWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(photosDirectoryProvider).value;
    if (directory == null) return const SizedBox.shrink();

    return Image.file(
      File('${directory.path}/$name'),
      fit: fit,
      cacheWidth: decodeWidth,
      semanticLabel: context.l10n.attachedPhoto,
      errorBuilder: (_, _, _) =>
          Icon(Icons.broken_image_outlined, color: context.colors.muted),
    );
  }
}
