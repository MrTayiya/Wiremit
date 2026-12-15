import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'wm_button.dart';

enum WmBannerTone { neutral, success, warning }

class WmBanner extends StatelessWidget {
  const WmBanner({
    super.key,
    required this.message,
    required this.icon,
    this.tone = WmBannerTone.neutral,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final IconData icon;
  final WmBannerTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (Color background, Color accent, Color border) = switch (tone) {
      WmBannerTone.neutral => (c.surface, c.textSecondary, c.border),
      WmBannerTone.success => (c.successContainer, c.success, c.success),
      WmBannerTone.warning => (c.warningContainer, c.warning, c.warning),
    };

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(WmRadius.card),
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(icon, size: WmSizes.icon, color: accent),
                  ),
                  const SizedBox(width: WmSpacing.sm),
                  Expanded(
                    child: Text(
                      message,
                      style: WmTypography.body.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
              if (actionLabel != null && onAction != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: WmButton(
                    label: actionLabel!,
                    onPressed: onAction,
                    variant: WmButtonVariant.text,
                    expand: false,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}