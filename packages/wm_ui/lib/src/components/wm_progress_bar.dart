import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';

/// Determinate progress bar (0 to 1). Announces its percentage to screen
/// readers and animates with the standard motion token.
class WmProgressBar extends StatelessWidget {
  const WmProgressBar({super.key, required this.value, this.semanticLabel});

  final double value;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticLabel ?? 'Progress',
      value: '${(clamped * 100).round()}%',
      excludeSemantics: true,
      child: SizedBox(
        height: WmSpacing.sm,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(WmRadius.pill),
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(color: c.border.withValues(alpha: 0.35)),
              ),
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: clamped),
                  duration: WmMotion.of(context),
                  curve: WmMotion.curve,
                  builder: (context, animated, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: animated,
                    child: ColoredBox(color: c.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}