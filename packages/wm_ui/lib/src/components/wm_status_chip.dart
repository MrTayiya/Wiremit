import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum WmChipTone { success, warning, error, neutral }

/// Pending = warning, Paid/Active = success, Failed = error,
/// Cancelled = neutral. The status is always written out, never colour alone.
class WmStatusChip extends StatelessWidget {
  const WmStatusChip({super.key, required this.label, required this.tone});

  final String label;
  final WmChipTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (Color background, Color foreground) = switch (tone) {
      WmChipTone.success => (c.successContainer, c.success),
      WmChipTone.warning => (c.warningContainer, c.warning),
      WmChipTone.error => (c.errorContainer, c.error),
      WmChipTone.neutral => (c.border.withValues(alpha: 0.18), c.textSecondary),
    };

    return Semantics(
      label: 'Status: $label',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(WmRadius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpacing.md,
            vertical: WmSpacing.xs,
          ),
          child: Text(
            label,
            style: WmTypography.caption.copyWith(
              color: foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}