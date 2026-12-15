import 'package:material_ui/material_ui.dart';

/// 4 pt spacing grid and screen padding.
abstract final class WmSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screenPadding = 20;
}

/// Corner radii: inputs 8, cards 12, buttons and chips are pills.
abstract final class WmRadius {
  static const double input = 8;
  static const double card = 12;
  static const double pill = 999;
}

/// Fixed sizes from the design language.
abstract final class WmSizes {
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double icon = 24;
  static const double iconStroke = 1.5;
}

/// 200 ms ease-out, and none at all when the system asks for reduced motion.
abstract final class WmMotion {
  static const Duration standard = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : standard;
}