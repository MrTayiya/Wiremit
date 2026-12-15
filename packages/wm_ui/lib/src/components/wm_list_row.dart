import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// One line in a list: leading widget, title, subtitle, trailing
/// widget. Tappable only when `onTap` is given.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Overrides what a screen reader says for the whole row.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpacing.md),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: WmSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: WmTypography.body.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style:
                        WmTypography.caption.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: WmSpacing.md),
            trailing!,
          ],
        ],
      ),
    );

    final sized = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
      child: row,
    );

    final Widget tile = onTap == null
        ? sized
        : Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(WmRadius.input),
              child: sized,
            ),
          );

    return MergeSemantics(
      child: Semantics(
        label: semanticLabel,
        button: onTap != null,
        excludeSemantics: semanticLabel != null,
        child: tile,
      ),
    );
  }
}