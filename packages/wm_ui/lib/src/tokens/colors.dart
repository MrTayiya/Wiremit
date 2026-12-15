import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens. Components never use raw hex values; they read
/// these through `context.wmColors`.
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.error,
    required this.errorContainer,
  });

  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color error;
  final Color errorContainer;

  static const light = WmColors(
    background: Color(0xFFF6F8F6),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF101612),
    textSecondary: Color(0xFF46504A),
    border: Color(0xFF838D87),
    primary: Color(0xFF1B7F3B),
    primaryPressed: Color(0xFF14602C),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF1A7A38),
    successContainer: Color(0xFFE3F4E8),
    warning: Color(0xFF8A5300),
    warningContainer: Color(0xFFFFF1D2),
    error: Color(0xFFB3261E),
    errorContainer: Color(0xFFFCE8E6),
  );

  static const dark = WmColors(
    background: Color(0xFF0D110F),
    surface: Color(0xFF171C19),
    textPrimary: Color(0xFFF1F5F2),
    textSecondary: Color(0xFFA7B2AC),
    border: Color(0xFF69746E),
    primary: Color(0xFF4CC273),
    primaryPressed: Color(0xFF3AA85F),
    onPrimary: Color(0xFF06210F),
    success: Color(0xFF5BD184),
    successContainer: Color(0xFF16301F),
    warning: Color(0xFFF2B84B),
    warningContainer: Color(0xFF3A2C0C),
    error: Color(0xFFFF8A80),
    errorContainer: Color(0xFF3D1A17),
  );

  @override
  WmColors copyWith({
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? error,
    Color? errorContainer,
  }) {
    return WmColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
    );
  }

  @override
  WmColors lerp(ThemeExtension<WmColors>? other, double t) {
    if (other is! WmColors) return this;
    return WmColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
    );
  }
}

extension WmColorsContext on BuildContext {
  /// The active palette (light or dark) for this part of the widget tree.
  WmColors get wmColors => Theme.of(this).extension<WmColors>()!;
}