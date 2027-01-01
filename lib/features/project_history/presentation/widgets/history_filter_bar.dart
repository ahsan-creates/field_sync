import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/core/theme/app_spacing.dart';

class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  static const double height = 48;

  final ObservationStatus? selectedStatus;
  final ValueChanged<ObservationStatus?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterChip(
            label: 'All',
            isSelected: selectedStatus == null,
            onSelected: () => onStatusChanged(null),
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: 'Synced',
            isSelected: selectedStatus == ObservationStatus.synced,
            onSelected: () => onStatusChanged(ObservationStatus.synced),
            color: AppColors.success,
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: 'Pending',
            isSelected: selectedStatus == ObservationStatus.pending,
            onSelected: () => onStatusChanged(ObservationStatus.pending),
            color: AppColors.pending,
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: 'Failed',
            isSelected: selectedStatus == ObservationStatus.failed,
            onSelected: () => onStatusChanged(ObservationStatus.failed),
            color: AppColors.failed,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.color,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: activeColor,
      backgroundColor: AppColors.fill,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: AppColors.border),
    );
  }
}
