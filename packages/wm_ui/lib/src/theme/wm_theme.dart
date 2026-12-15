import 'package:material_ui/material_ui.dart';

import '../tokens/colors.dart';
import '../tokens/typography.dart';

/// Turns the tokens into Flutter [ThemeData].This file is thin because all values
/// come from the tokens.
abstract final class WmTheme {
  static ThemeData light() => _build(WmColors.light, Brightness.light);
  static ThemeData dark() => _build(WmColors.dark, Brightness.dark);

  static ThemeData _build(WmColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: c.background,
      surface: c.surface,
      onSurface: c.textPrimary,
    );

    final textTheme = const TextTheme(
      displayLarge: WmTypography.display,
      titleLarge: WmTypography.title,
      titleMedium: WmTypography.heading,
      bodyLarge: WmTypography.body,
      bodyMedium: WmTypography.body,
      bodySmall: WmTypography.caption,
      labelLarge: WmTypography.button,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      textTheme: textTheme,
      dividerColor: c.border,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle:
            WmTypography.heading.copyWith(color: c.textPrimary),
      ),
      extensions: <ThemeExtension<dynamic>>[c],
    );
  }
}