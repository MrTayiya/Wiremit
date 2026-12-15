import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

/// WCAG 2.x contrast ratio between two colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final palettes = {'light': WmColors.light, 'dark': WmColors.dark};

  palettes.forEach((name, c) {
    group('$name palette meets WCAG AA', () {
      final textPairs = <String, (Color, Color)>{
        'textPrimary on background': (c.textPrimary, c.background),
        'textPrimary on surface': (c.textPrimary, c.surface),
        'textSecondary on background': (c.textSecondary, c.background),
        'textSecondary on surface': (c.textSecondary, c.surface),
        'onPrimary on primary': (c.onPrimary, c.primary),
        'onPrimary on primaryPressed': (c.onPrimary, c.primaryPressed),
        'primary on background': (c.primary, c.background),
        'primary on surface': (c.primary, c.surface),
        'success on successContainer': (c.success, c.successContainer),
        'warning on warningContainer': (c.warning, c.warningContainer),
        'error on errorContainer': (c.error, c.errorContainer),
        'success on surface': (c.success, c.surface),
        'warning on surface': (c.warning, c.surface),
        'error on surface': (c.error, c.surface),
      };

      textPairs.forEach((label, pair) {
        test('$label is at least 4.5:1', () {
          expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
        });
      });

      test('border is at least 3:1 on background and surface', () {
        expect(contrast(c.border, c.background), greaterThanOrEqualTo(3.0));
        expect(contrast(c.border, c.surface), greaterThanOrEqualTo(3.0));
      });
    });
  });
}