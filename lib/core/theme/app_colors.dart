import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens for the Smart Hydroponics design system.
///
/// Widgets read these through `context.colors` so that every screen follows
/// the same forest-green, white and teal palette in light and dark mode.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.accent,
    required this.teal,
    required this.tealText,
    required this.tealSoft,
    required this.success,
    required this.successText,
    required this.successSoft,
    required this.warning,
    required this.warningText,
    required this.warningSoft,
    required this.danger,
    required this.dangerText,
    required this.dangerSoft,
    required this.heroStart,
    required this.heroEnd,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;

  final Color textPrimary;
  final Color textSecondary;

  /// Primary action / button fill.
  final Color primary;
  final Color onPrimary;

  /// Soft green tint used behind brand icons and selected elements.
  final Color primarySoft;

  /// Green accent that stays legible when placed directly on [background].
  final Color accent;

  final Color teal;
  final Color tealText;
  final Color tealSoft;

  final Color success;
  final Color successText;
  final Color successSoft;

  final Color warning;
  final Color warningText;
  final Color warningSoft;

  final Color danger;
  final Color dangerText;
  final Color dangerSoft;

  final Color heroStart;
  final Color heroEnd;
  final Color shadow;

  static const AppColors light = AppColors(
    background: Color(0xFFF7F9F5),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF4ED),
    border: Color(0xFFE1E9DF),
    textPrimary: Color(0xFF202820),
    textSecondary: Color(0xFF647168),
    primary: Color(0xFF164B35),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFE4F0E8),
    accent: Color(0xFF164B35),
    teal: Color(0xFF20A89E),
    tealText: Color(0xFF0D7A73),
    tealSoft: Color(0xFFE3F5F2),
    success: Color(0xFF4F9D69),
    successText: Color(0xFF226B41),
    successSoft: Color(0xFFE5F3EA),
    warning: Color(0xFFF2B544),
    warningText: Color(0xFF845605),
    warningSoft: Color(0xFFFEF3DC),
    danger: Color(0xFFD9534F),
    dangerText: Color(0xFFA5312D),
    dangerSoft: Color(0xFFFCEAE9),
    heroStart: Color(0xFF1B573E),
    heroEnd: Color(0xFF0D3324),
    shadow: Color(0x0F164B35),
  );

  static const AppColors dark = AppColors(
    background: Color(0xFF09120E),
    surface: Color(0xFF111F18),
    surfaceMuted: Color(0xFF182A21),
    border: Color(0xFF233A2E),
    textPrimary: Color(0xFFF0F6F1),
    textSecondary: Color(0xFF98ACA0),
    primary: Color(0xFF2F8057),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFF163525),
    accent: Color(0xFF7AD59B),
    teal: Color(0xFF2BB8AD),
    tealText: Color(0xFF5AD4CA),
    tealSoft: Color(0xFF12312F),
    success: Color(0xFF5DB77D),
    successText: Color(0xFF8FE0AE),
    successSoft: Color(0xFF173327),
    warning: Color(0xFFF2B544),
    warningText: Color(0xFFFFD58A),
    warningSoft: Color(0xFF3A2C12),
    danger: Color(0xFFE36560),
    dangerText: Color(0xFFFFA09B),
    dangerSoft: Color(0xFF3B1C1B),
    heroStart: Color(0xFF1A5239),
    heroEnd: Color(0xFF0C3022),
    shadow: Color(0x66000000),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? accent,
    Color? teal,
    Color? tealText,
    Color? tealSoft,
    Color? success,
    Color? successText,
    Color? successSoft,
    Color? warning,
    Color? warningText,
    Color? warningSoft,
    Color? danger,
    Color? dangerText,
    Color? dangerSoft,
    Color? heroStart,
    Color? heroEnd,
    Color? shadow,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      teal: teal ?? this.teal,
      tealText: tealText ?? this.tealText,
      tealSoft: tealSoft ?? this.tealSoft,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;

    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealText: Color.lerp(tealText, other.tealText, t)!,
      tealSoft: Color.lerp(tealSoft, other.tealSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerText: Color.lerp(dangerText, other.dangerText, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
