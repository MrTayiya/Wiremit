import 'package:flutter/painting.dart';

/// Colours of the physical card artwork. The card looks the same in light and
/// dark mode, like a real card, so it has its own tokens.
abstract final class WmCardPalette {
  static const Color face = Color(0xFF161B18);
  static const Color onFace = Color(0xFFFFFFFF);
  static const Color onFaceMuted = Color(0xFFC3CCC7);
}