import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';
import 'wm_button.dart';

class WmStateView extends StatelessWidget {
  const WmStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: WmSpacing.xl,
          horizontal: WmSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: WmSizes.icon * 2, color: c.textSecondary),
            ),
            const SizedBox(height: WmSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WmTypography.heading.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: WmSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: WmTypography.body.copyWith(color: c.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: WmSpacing.lg),
              WmButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}