import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_colors.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';

class SyncHealthCard extends StatelessWidget {
  const SyncHealthCard({
    super.key,
    required this.percentage,
    this.onTap,
  });

  final double percentage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Determine status message based on percentage
    final statusMsg = percentage >= 1.0 
        ? 'All systems operational. Local data is secured.'
        : 'Some observations are pending sync.';
    
    return AppCard(
      color: AppColors.primary,
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sync Health',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  statusMsg,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 64,
                width: 64,
                child: CircularProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  strokeWidth: 8,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              Text(
                '${(percentage * 100).toInt()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
