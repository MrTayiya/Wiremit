import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';

/// Grey placeholder shown while content loads. It pulses gently, and stays
/// still when the system asks for reduced motion. Decorative: the screen that
/// uses it describes the loading state to screen readers.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = WmRadius.input,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final alpha = 0.18 + 0.14 * WmMotion.curve.transform(_controller.value);
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: c.border.withValues(alpha: alpha),
              shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius:
                  widget.circle ? null : BorderRadius.circular(widget.radius),
            ),
          );
        },
      ),
    );
  }
}