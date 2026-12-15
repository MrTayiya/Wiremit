import 'package:material_ui/material_ui.dart';

import '../tokens/card_palette.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// Compact card summary: mini card artwork, name, masked number and a status
/// widget. Only the last four digits are ever shown.
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.title,
    required this.last4,
    required this.status,
    this.onTap,
  });

  final String title;
  final String last4;
  final Widget status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(WmRadius.card),
            side: BorderSide(color: c.border.withValues(alpha: 0.4)),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(WmSpacing.md),
              child: Row(
                children: [
                  const _MiniCard(),
                  const SizedBox(width: WmSpacing.md),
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
                        Semantics(
                          label: 'Card ending in $last4',
                          excludeSemantics: true,
                          child: Text(
                            '•••• $last4',
                            style: WmTypography.caption.copyWith(
                              color: c.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: WmSpacing.sm),
                  status,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 36,
        decoration: BoxDecoration(
          color: WmCardPalette.face,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}