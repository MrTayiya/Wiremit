import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/typography.dart';

/// Money with tabular figures. Takes an already formatted value, because
/// formatting lives in shared formatters, not in the UI.
/// `hidden` shows dots and tells screen readers the amount is hidden.
class WmAmountDisplay extends StatelessWidget {
  const WmAmountDisplay({
    super.key,
    required this.currency,
    required this.formattedValue,
    this.hidden = false,
    this.compact = false,
  });

  final String currency;
  final String formattedValue;
  final bool hidden;

  /// Smaller version for list rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final base = compact
        ? WmTypography.body.copyWith(
            fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
        : WmTypography.display;

    return Semantics(
      label: hidden ? 'Amount hidden' : '$formattedValue $currency',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          hidden ? '$currency ••••••' : '$currency $formattedValue',
          maxLines: 1,
          style: base.copyWith(color: c.textPrimary),
        ),
      ),
    );
  }
}