import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum WmButtonVariant { primary, secondary, text }

/// Pill button: filled (primary), outlined (secondary) or text.
/// Passing `onPressed: null` shows the disabled look.
class WmButton extends StatefulWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final IconData? icon;
  final String? semanticLabel;

  @override
  State<WmButton> createState() => _WmButtonState();
}

class _WmButtonState extends State<WmButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final looksEnabled = widget.onPressed != null;
    final canTap = looksEnabled && !widget.isLoading;
    final isText = widget.variant == WmButtonVariant.text;

    final (Color background, Color foreground, Color? outline) =
        switch (widget.variant) {
      WmButtonVariant.primary => (
          !looksEnabled
              ? c.border.withValues(alpha: 0.25)
              : (_pressed ? c.primaryPressed : c.primary),
          looksEnabled ? c.onPrimary : c.textSecondary,
          null,
        ),
      WmButtonVariant.secondary => (
          _pressed && looksEnabled
              ? c.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          looksEnabled ? c.primary : c.textSecondary,
          looksEnabled ? c.primary : c.border,
        ),
      WmButtonVariant.text => (
          _pressed && looksEnabled
              ? c.primary.withValues(alpha: 0.10)
              : Colors.transparent,
          looksEnabled ? c.primary : c.textSecondary,
          null,
        ),
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading)
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        else ...[
          if (widget.icon != null) ...[
            Icon(widget.icon, size: WmSizes.icon, color: foreground),
            const SizedBox(width: WmSpacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: WmTypography.button.copyWith(color: foreground),
            ),
          ),
        ],
      ],
    );

    final spoken = widget.semanticLabel ?? widget.label;

    return SizedBox(
      width: widget.expand ? double.infinity : null,
      child: Semantics(
        button: true,
        enabled: canTap,
        label: widget.isLoading ? '$spoken, loading' : spoken,
        onTap: canTap ? widget.onPressed : null,
        excludeSemantics: true,
        child: Material(
          color: background,
          animationDuration: WmMotion.of(context),
          shape: StadiumBorder(
            side: outline == null
                ? BorderSide.none
                : BorderSide(color: outline, width: 1.5),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: canTap ? widget.onPressed : null,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    isText ? WmSizes.minTouchTarget : WmSizes.buttonHeight,
                minWidth: WmSizes.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.xl,
                  vertical: WmSpacing.sm,
                ),
                child: Center(
                  widthFactor: widget.expand ? null : 1,
                  heightFactor: 1,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}