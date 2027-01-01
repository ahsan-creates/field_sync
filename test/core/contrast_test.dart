import 'package:field_sync/core/theme/app_lighting.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Contrast worked out from the color values. The guideline in the screen tests
/// samples drawn pixels, which differ between macOS and the Linux used by CI.
double contrast(Color a, Color b) {
  final first = a.computeLuminance() + 0.05;
  final second = b.computeLuminance() + 0.05;
  return first > second ? first / second : second / first;
}

/// What WCAG asks of small text.
const double minimum = 4.5;

void main() {
  for (final (name, theme) in [
    ('light', () => AppTheme.light),
    ('dark', () => AppTheme.dark),
  ]) {
    test('$name: text colors can be read on every background', () {
      final data = theme();
      final colors = data.extension<AppPalette>()!;
      final dark = data.brightness == Brightness.dark;
      // The strongest the ambient light gets, at its source.
      final lit = Color.alphaBlend(
        colors.primary.withValues(
          alpha: dark
              ? AppLighting.glowOpacityDark
              : AppLighting.glowOpacityLight,
        ),
        colors.background,
      );
      // Glass over the most unhelpful thing that could scroll behind it.
      Color glassOver(Color behind) => Color.alphaBlend(
        colors.surface.withValues(alpha: AppLighting.glassOpacity),
        behind,
      );
      final backgrounds = {
        'lit background': lit,
        'background': colors.background,
        'scaffold': data.scaffoldBackgroundColor,
        'card': data.cardColor,
      };
      final problems = <String>[];

      void check(String what, Color text, Color behind) {
        final ratio = contrast(text, behind);
        if (ratio < minimum) {
          problems.add('$what ${ratio.toStringAsFixed(2)}');
        }
      }

      for (final MapEntry(key: where, value: behind) in backgrounds.entries) {
        check('primary text on $where', colors.textPrimary, behind);
        check('secondary text on $where', colors.textSecondary, behind);
        check('small text on $where', data.textTheme.bodySmall!.color!, behind);
        check('primary on $where', colors.primary, behind);
        check('accent text on $where', colors.accentText, behind);
        check('error on $where', colors.error, behind);
        // Status labels sit on a faint tint of their own color.
        for (final (status, color) in [
          ('synced', colors.success),
          ('pending', colors.pending),
          ('failed', colors.failed),
        ]) {
          check(
            '$status label on $where',
            color,
            Color.alphaBlend(color.withValues(alpha: 0.12), behind),
          );
        }
      }
      // Bars, sheets and dialogs hold plain text and buttons, no status labels.
      for (final behind in [const Color(0xFF000000), const Color(0xFFFFFFFF)]) {
        final glass = glassOver(behind);
        check('primary text on glass', colors.textPrimary, glass);
        check('secondary text on glass', colors.textSecondary, glass);
        check('small text on glass', data.textTheme.bodySmall!.color!, glass);
        check('primary on glass', colors.primary, glass);
        check('error on glass', colors.error, glass);
      }
      // Filled buttons and selected chips.
      for (final (fill, color) in [
        ('primary', colors.primary),
        ('synced', colors.success),
        ('pending', colors.pending),
        ('failed', colors.failed),
      ]) {
        check('text on $fill', colors.onPrimary, color);
      }

      expect(problems, isEmpty);
    });
  }
}
