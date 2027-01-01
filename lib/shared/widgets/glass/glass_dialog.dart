import 'package:field_sync/core/theme/app_radius.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
  });

  static const double _maxWidth = 400;

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: GlassContainer(
          borderRadius: AppRadius.dialog,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Text(title, style: theme.textTheme.headlineSmall),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  content,
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      overflowAlignment: OverflowBarAlignment.end,
                      spacing: AppSpacing.sm,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
