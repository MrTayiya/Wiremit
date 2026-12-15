import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

/// "Step 2 of 3: Liveness" with one bar per step. `current` starts at 1.
class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.current,
    required this.total,
    this.label,
  }) : assert(current >= 1 && current <= total);

  final int current;
  final int total;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final text = label == null
        ? 'Step $current of $total'
        : 'Step $current of $total: $label';

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                if (i > 1) const SizedBox(width: WmSpacing.xs),
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current
                          ? c.textPrimary
                          : c.border.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(WmRadius.pill),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(
            text,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}