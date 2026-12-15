import 'package:material_ui/material_ui.dart';

import '../tokens/card_palette.dart';
import '../tokens/colors.dart';
import '../tokens/layout.dart';
import '../tokens/typography.dart';

enum WmWalletKind { apple, google }

class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.kind,
    required this.onPressed,
  });

  final WmWalletKind kind;
  final VoidCallback? onPressed;

  static String labelFor(WmWalletKind kind) => switch (kind) {
        WmWalletKind.apple => 'Add to Apple Wallet',
        WmWalletKind.google => 'Add to Google Wallet',
      };

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final label = labelFor(kind);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: SizedBox(
        width: double.infinity,
        child: Semantics(
          button: true,
          enabled: enabled,
          label: label,
          onTap: onPressed,
          excludeSemantics: true,
          child: Material(
            color: WmWalletPalette.background,
            // On a dark screen a thin outline keeps the black button visible.
            shape: StadiumBorder(
              side: dark ? BorderSide(color: c.border) : BorderSide.none,
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onPressed,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: WmSizes.buttonHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: WmSpacing.xl,
                    vertical: WmSpacing.sm,
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: WmSizes.icon,
                          color: WmWalletPalette.foreground,
                        ),
                        const SizedBox(width: WmSpacing.sm),
                        Flexible(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: WmTypography.button.copyWith(
                              color: WmWalletPalette.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}