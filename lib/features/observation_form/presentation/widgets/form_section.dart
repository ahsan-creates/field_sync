import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/core/theme/app_palette.dart';

class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: context.colors.primary,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        child,
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
