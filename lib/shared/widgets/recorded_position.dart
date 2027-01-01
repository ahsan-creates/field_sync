import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/utils/app_utils.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/l10n/l10n.dart';

/// When and where an observation was made. Neither can be edited.
class RecordedPosition extends StatelessWidget {
  const RecordedPosition({super.key, required this.observation});

  final Observation observation;

  @override
  Widget build(BuildContext context) {
    final latitude = observation.latitude;
    final longitude = observation.longitude;
    final accuracy = observation.accuracy;
    final String position;
    if (latitude == null || longitude == null) {
      position = context.l10n.noPosition;
    } else {
      position = [
        AppUtils.formatLocation(latitude, longitude),
        if (accuracy != null) '± ${accuracy.toStringAsFixed(1)}m',
      ].join('  ');
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppUtils.formatDateTime(observation.timestamp)),
          const SizedBox(height: AppSpacing.sm),
          Text(position),
        ],
      ),
    );
  }
}
