import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/shared/domain/models/location_fix.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';

class GPSSensorCard extends StatelessWidget {
  const GPSSensorCard({
    super.key,
    required this.location,
    required this.onRefresh,
    required this.onOpenSettings,
  });

  final AsyncValue<LocationFix> location;
  final VoidCallback onRefresh;
  final ValueChanged<LocationFailureReason> onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.1),
              borderRadius: AppSpacing.radiusMd,
            ),
            child: Icon(
              Icons.gps_fixed,
              color: context.colors.primary,
              size: 28,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SATELLITE POSITION',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ..._content(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    // While reading again, show progress rather than the previous result.
    if (location.isLoading) {
      return const [
        Row(
          children: [
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: AppSpacing.sm),
            Flexible(child: Text('Finding your position...')),
          ],
        ),
      ];
    }

    if (location.hasError) {
      final error = location.error;
      final reason = error is LocationFailure
          ? error.reason
          : LocationFailureReason.unavailable;
      return [
        Text(_message(reason)),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            TextButton(onPressed: onRefresh, child: const Text('Try again')),
            if (reason != LocationFailureReason.unavailable)
              TextButton(
                onPressed: () => onOpenSettings(reason),
                child: const Text('Open settings'),
              ),
          ],
        ),
      ];
    }

    final fix = location.requireValue;
    return [
      Text(
        AppUtils.formatLocation(fix.latitude, fix.longitude),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontFamily: 'monospace',
          fontWeight: FontWeight.bold,
          color: context.colors.textPrimary,
          fontSize: 18,
        ),
      ),
      Row(
        children: [
          _AccuracyChip(accuracy: fix.accuracy),
          const Spacer(),
          IconButton(
            onPressed: onRefresh,
            tooltip: 'Update position',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    ];
  }

  String _message(LocationFailureReason reason) => switch (reason) {
    LocationFailureReason.serviceDisabled => 'Location is turned off.',
    LocationFailureReason.permissionDenied =>
      'Location permission was not given.',
    LocationFailureReason.permissionDeniedForever =>
      'Location permission is blocked. Allow it in settings.',
    LocationFailureReason.unavailable =>
      'Could not find your position. Try again in the open.',
  };
}

class _AccuracyChip extends StatelessWidget {
  const _AccuracyChip({required this.accuracy});

  /// Above this, the position is flagged as imprecise.
  static const double _goodAccuracyMetres = 10;

  final double accuracy;

  @override
  Widget build(BuildContext context) {
    final color = accuracy < _goodAccuracyMetres
        ? context.colors.success
        : context.colors.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppSpacing.radiusSm,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '± ${accuracy.toStringAsFixed(1)}m',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
