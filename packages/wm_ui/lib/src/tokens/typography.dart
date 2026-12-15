import 'package:material_ui/material_ui.dart';

/// Type scale from the design language. Colour is applied by the theme or by
/// the component, so these styles work in both light and dark.
abstract final class WmTypography {
  static const _family = 'Poppins';
  static const _package = 'wm_ui';
  static const _tabular = [FontFeature.tabularFigures()];

  /// Amounts and balances (tabular figures so digits line up).
  static const display = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  static const title = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
  );

  static const heading = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );

  static const body = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );

  static const caption = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  static const button = TextStyle(
    fontFamily: _family,
    package: _package,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );
}