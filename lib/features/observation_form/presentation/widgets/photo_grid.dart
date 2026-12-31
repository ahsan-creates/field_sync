import 'dart:io';

import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Thumbnails of the chosen photos, then empty slots for more.
class PhotoGrid extends ConsumerWidget {
  const PhotoGrid({
    super.key,
    required this.photos,
    required this.maxPhotos,
    required this.isAdding,
    required this.onAdd,
    required this.onRemove,
  });

  static const int _columns = 3;

  final List<String> photos;
  final int maxPhotos;

  /// A photo is on its way; the next empty slot shows progress.
  final bool isAdding;

  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(photosDirectoryProvider).value;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: maxPhotos,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
      ),
      itemBuilder: (context, index) {
        if (index < photos.length) {
          return _Thumbnail(
            key: ValueKey(photos[index]),
            directory: directory,
            name: photos[index],
            onRemove: () => onRemove(photos[index]),
          );
        }
        return _EmptySlot(
          isLoading: isAdding && index == photos.length,
          onTap: isAdding ? null : onAdd,
        );
      },
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    super.key,
    required this.directory,
    required this.name,
    required this.onRemove,
  });

  /// Decoding at full size would use far more memory than a thumbnail needs.
  static const int _decodeWidth = 400;

  final Directory? directory;
  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final folder = directory;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: AppSpacing.radiusMd,
          child: ColoredBox(
            color: Colors.grey.shade200,
            child: folder == null
                ? null
                : Image.file(
                    File('${folder.path}/$name'),
                    fit: BoxFit.cover,
                    cacheWidth: _decodeWidth,
                    semanticLabel: 'Attached photo',
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.grey,
                    ),
                  ),
          ),
        ),
        Positioned(
          top: AppSpacing.xs,
          right: AppSpacing.xs,
          child: IconButton.filled(
            tooltip: 'Remove photo',
            onPressed: onRemove,
            iconSize: 14,
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black54,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.isLoading, required this.onTap});

  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add photo',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.radiusMd,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: AppSpacing.radiusMd,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(
                  Icons.add_a_photo_outlined,
                  color: Colors.grey.shade400,
                  size: 28,
                ),
        ),
      ),
    );
  }
}
