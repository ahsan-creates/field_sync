import 'package:material_ui/material_ui.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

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
            label: context.l10n.filterAll,
            isSelected: selectedStatus == null,
            onSelected: () => onStatusChanged(null),
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: context.l10n.statusSynced,
            isSelected: selectedStatus == ObservationStatus.synced,
            onSelected: () => onStatusChanged(ObservationStatus.synced),
            color: context.colors.success,
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: context.l10n.statusPending,
            isSelected: selectedStatus == ObservationStatus.pending,
            onSelected: () => onStatusChanged(ObservationStatus.pending),
            color: context.colors.pending,
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: context.l10n.statusFailed,
            isSelected: selectedStatus == ObservationStatus.failed,
            onSelected: () => onStatusChanged(ObservationStatus.failed),
            color: context.colors.failed,
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: context.l10n.statusNotUploaded,
            isSelected: selectedStatus == ObservationStatus.notUploaded,
            onSelected: () => onStatusChanged(ObservationStatus.notUploaded),
            color: context.colors.textSecondary,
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
    final activeColor = color ?? context.colors.primary;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? context.colors.onPrimary
              : context.colors.textPrimary,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: activeColor,
      backgroundColor: context.colors.fill,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      side: isSelected
          ? BorderSide.none
          : BorderSide(color: context.colors.border),
    );
  }
}
