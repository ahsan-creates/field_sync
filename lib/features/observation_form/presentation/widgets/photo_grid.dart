import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/widgets/photo_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

/// Thumbnails of the chosen photos, then empty slots for more.
class PhotoGrid extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: maxPhotos,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemBuilder: (context, index) {
        if (index < photos.length) {
          return _Thumbnail(
            key: ValueKey(photos[index]),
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
  const _Thumbnail({super.key, required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: AppRadius.md,
          child: ColoredBox(
            color: context.colors.fillStrong,
            child: PhotoImage(
              name: name,
              decodeWidth: PhotoImage.thumbnailWidth,
            ),
          ),
        ),
        Positioned(
          top: AppSpacing.xs,
          right: AppSpacing.xs,
          child: IconButton.filled(
            tooltip: context.l10n.removePhoto,
            onPressed: onRemove,
            iconSize: 16,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.photoScrim,
              foregroundColor: AppColors.onPhoto,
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
      label: context.l10n.addPhoto,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.md,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.fillSubtle,
            borderRadius: AppRadius.md,
            border: Border.all(color: context.colors.border),
          ),
          child: isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(
                  Icons.add_a_photo_outlined,
                  color: context.colors.placeholder,
                  size: 32,
                ),
        ),
      ),
    );
  }
}
