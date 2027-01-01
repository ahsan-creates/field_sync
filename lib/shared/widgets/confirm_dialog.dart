import 'package:field_sync/shared/widgets/glass/glass_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/l10n/l10n.dart';

/// Asks a yes or no question. Dismissing the dialog means no.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => GlassDialog(
      title: title,
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: isDestructive
              ? TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                )
              : null,
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks before something is thrown away.
Future<bool> confirmDiscard(
  BuildContext context, {
  required String title,
  required String message,
}) => confirmAction(
  context,
  title: title,
  message: message,
  confirmLabel: context.l10n.discard,
  cancelLabel: context.l10n.keep,
  isDestructive: true,
);
