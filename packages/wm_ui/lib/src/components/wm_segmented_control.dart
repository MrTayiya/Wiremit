import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

class WmSegment<T> {
  const WmSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Pill-shaped single choice switch, for example Passport / National ID /
/// Licence. Dark fill marks the selected option; green stays reserved for
/// primary actions.
class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<WmSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final duration = WmMotion.of(context);

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(WmRadius.pill),
          border: Border.all(color: c.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.xs),
          child: Row(
            children: [
              for (final segment in segments)
                Expanded(
                  child: _SegmentTile(
                    label: segment.label,
                    selected: segment.value == value,
                    duration: duration,
                    onTap: () => onChanged(segment.value),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentTile extends StatelessWidget {
  const _SegmentTile({
    required this.label,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: WmMotion.curve,
            constraints:
                const BoxConstraints(minHeight: WmSizes.minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.sm),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? c.textPrimary : Colors.transparent,
              borderRadius: BorderRadius.circular(WmRadius.pill),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: WmTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? c.background : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}