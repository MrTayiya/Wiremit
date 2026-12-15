import 'package:material_ui/material_ui.dart';

import '../tokens/card_palette.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

class WmCardFace extends StatelessWidget {
  const WmCardFace({
    super.key,
    required this.brand,
    required this.numberText,
    required this.holderName,
    required this.expiryText,
    required this.semanticLabel,
  });

  final String brand;
  final String numberText;
  final String holderName;
  final String expiryText;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: WmCardPalette.face,
          borderRadius: BorderRadius.circular(WmRadius.card),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 200),
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'wiremit',
                        style: WmTypography.heading.copyWith(
                          color: WmCardPalette.onFace,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      brand.toUpperCase(),
                      style: WmTypography.caption.copyWith(
                        color: WmCardPalette.onFaceMuted,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: WmSpacing.xl),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    numberText,
                    maxLines: 1,
                    style: WmTypography.heading.copyWith(
                      color: WmCardPalette.onFace,
                      letterSpacing: 1.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: WmSpacing.xl),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        holderName,
                        style: WmTypography.caption
                            .copyWith(color: WmCardPalette.onFaceMuted),
                      ),
                    ),
                    const SizedBox(width: WmSpacing.sm),
                    Text(
                      expiryText,
                      style: WmTypography.caption.copyWith(
                        color: WmCardPalette.onFaceMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}