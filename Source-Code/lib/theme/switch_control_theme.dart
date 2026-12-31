import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for the SwitchControl navy, white & purple system.
@immutable
class SwitchControlColors extends ThemeExtension<SwitchControlColors> {
  const SwitchControlColors({
    required this.navy,
    required this.deepNavy,
    required this.indigo,
    required this.purple,
    required this.purpleBright,
    required this.purpleSoft,
    required this.surfaceCanvas,
    required this.surfaceCard,
    required this.surfaceSubtle,
    required this.border,
    required this.shadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
    required this.railBackground,
    required this.heroStart,
    required this.heroMid,
    required this.heroEnd,
  });

  final Color navy;
  final Color deepNavy;
  final Color indigo;
  final Color purple;
  final Color purpleBright;
  final Color purpleSoft;
  final Color surfaceCanvas;
  final Color surfaceCard;
  final Color surfaceSubtle;
  final Color border;
  final Color shadow;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;
  final Color railBackground;
  final Color heroStart;
  final Color heroMid;
  final Color heroEnd;

  List<Color> get heroGradient => [heroStart, heroMid, heroEnd];

  List<BoxShadow> get softShadow => [
        BoxShadow(
          color: shadow.withValues(alpha: 0.06),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: shadow.withValues(alpha: 0.03),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  List<BoxShadow> get purpleGlow => [
        BoxShadow(
          color: purple.withValues(alpha: 0.24),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static const light = SwitchControlColors(
    navy: Color(0xFF0F172A),
    deepNavy: Color(0xFF090E1D),
    indigo: Color(0xFF1E2B5C),
    purple: Color(0xFF6D28D9),
    purpleBright: Color(0xFF8B5CF6),
    purpleSoft: Color(0xFFF2ECFF),
    surfaceCanvas: Color(0xFFF5F6FB),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEF0F7),
    border: Color(0xFFE2E6F0),
    shadow: Color(0xFF0F172A),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    success: Color(0xFF047857),
    successSoft: Color(0xFFECFDF5),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFFFBEB),
    error: Color(0xFFB91C1C),
    errorSoft: Color(0xFFFEF2F2),
    railBackground: Color(0xFF0F172A),
    heroStart: Color(0xFF0F172A),
    heroMid: Color(0xFF1E295E),
    heroEnd: Color(0xFF6D28D9),
  );

  static const dark = SwitchControlColors(
    navy: Color(0xFF131D3A),
    deepNavy: Color(0xFF070B16),
    indigo: Color(0xFF283775),
    purple: Color(0xFFA78BFA),
    purpleBright: Color(0xFFC4B5FD),
    purpleSoft: Color(0xFF241B4B),
    surfaceCanvas: Color(0xFF080D1B),
    surfaceCard: Color(0xFF111932),
    surfaceSubtle: Color(0xFF1A2546),
    border: Color(0xFF25345E),
    shadow: Color(0xFF02040A),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF9FB0D0),
    success: Color(0xFF34D399),
    successSoft: Color(0xFF0B2F28),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF35260A),
    error: Color(0xFFF87171),
    errorSoft: Color(0xFF3A151A),
    railBackground: Color(0xFF0B1226),
    heroStart: Color(0xFF111A38),
    heroMid: Color(0xFF252364),
    heroEnd: Color(0xFF6D28D9),
  );

  static const lightHighContrast = SwitchControlColors(
    navy: Color(0xFF000000),
    deepNavy: Color(0xFF000000),
    indigo: Color(0xFF0F1D52),
    purple: Color(0xFF4C1D95),
    purpleBright: Color(0xFF5B21B6),
    purpleSoft: Color(0xFFE9D5FF),
    surfaceCanvas: Color(0xFFFFFFFF),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF1F5F9),
    border: Color(0xFF0F172A),
    shadow: Color(0xFF000000),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF1E293B),
    success: Color(0xFF065F46),
    successSoft: Color(0xFFD1FAE5),
    warning: Color(0xFF92400E),
    warningSoft: Color(0xFFFEF3C7),
    error: Color(0xFF991B1B),
    errorSoft: Color(0xFFFEE2E2),
    railBackground: Color(0xFF000000),
    heroStart: Color(0xFF000000),
    heroMid: Color(0xFF1E1B4B),
    heroEnd: Color(0xFF4C1D95),
  );

  static const darkHighContrast = SwitchControlColors(
    navy: Color(0xFF000000),
    deepNavy: Color(0xFF000000),
    indigo: Color(0xFF1E2A68),
    purple: Color(0xFFD8B4FE),
    purpleBright: Color(0xFFE9D5FF),
    purpleSoft: Color(0xFF2E1065),
    surfaceCanvas: Color(0xFF000000),
    surfaceCard: Color(0xFF0A0F1F),
    surfaceSubtle: Color(0xFF161E3A),
    border: Color(0xFFE2E8F0),
    shadow: Color(0xFF000000),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFE2E8F0),
    success: Color(0xFF6EE7B7),
    successSoft: Color(0xFF064E3B),
    warning: Color(0xFFFDE68A),
    warningSoft: Color(0xFF78350F),
    error: Color(0xFFFCA5A5),
    errorSoft: Color(0xFF7F1D1D),
    railBackground: Color(0xFF000000),
    heroStart: Color(0xFF020617),
    heroMid: Color(0xFF1E1B4B),
    heroEnd: Color(0xFF581C87),
  );

  @override
  SwitchControlColors copyWith({
    Color? navy,
    Color? deepNavy,
    Color? indigo,
    Color? purple,
    Color? purpleBright,
    Color? purpleSoft,
    Color? surfaceCanvas,
    Color? surfaceCard,
    Color? surfaceSubtle,
    Color? border,
    Color? shadow,
    Color? textPrimary,
    Color? textSecondary,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? error,
    Color? errorSoft,
    Color? railBackground,
    Color? heroStart,
    Color? heroMid,
    Color? heroEnd,
  }) {
    return SwitchControlColors(
      navy: navy ?? this.navy,
      deepNavy: deepNavy ?? this.deepNavy,
      indigo: indigo ?? this.indigo,
      purple: purple ?? this.purple,
      purpleBright: purpleBright ?? this.purpleBright,
      purpleSoft: purpleSoft ?? this.purpleSoft,
      surfaceCanvas: surfaceCanvas ?? this.surfaceCanvas,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      railBackground: railBackground ?? this.railBackground,
      heroStart: heroStart ?? this.heroStart,
      heroMid: heroMid ?? this.heroMid,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  SwitchControlColors lerp(
    covariant ThemeExtension<SwitchControlColors>? other,
    double t,
  ) {
    if (other is! SwitchControlColors) return this;
    return SwitchControlColors(
      navy: Color.lerp(navy, other.navy, t)!,
      deepNavy: Color.lerp(deepNavy, other.deepNavy, t)!,
      indigo: Color.lerp(indigo, other.indigo, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      purpleBright: Color.lerp(purpleBright, other.purpleBright, t)!,
      purpleSoft: Color.lerp(purpleSoft, other.purpleSoft, t)!,
      surfaceCanvas: Color.lerp(surfaceCanvas, other.surfaceCanvas, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      railBackground: Color.lerp(railBackground, other.railBackground, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroMid: Color.lerp(heroMid, other.heroMid, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

extension SwitchControlThemeContext on BuildContext {
  SwitchControlColors get scColors =>
      Theme.of(this).extension<SwitchControlColors>() ??
      SwitchControlColors.light;
}

/// Design tokens and Material 3 theme builders for SwitchControl.
abstract final class SwitchControlTheme {
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;

  static const double minTouchTarget = 48;
  static const double maxContentWidth = 1120;

  static const Duration fastMotion = Duration(milliseconds: 180);
  static const Duration normalMotion = Duration(milliseconds: 280);
  static const Duration slowMotion = Duration(milliseconds: 420);

  static ThemeData light({bool highContrast = false}) {
    final tokens = highContrast
        ? SwitchControlColors.lightHighContrast
        : SwitchControlColors.light;
    return _buildTheme(brightness: Brightness.light, tokens: tokens, highContrast: highContrast);
  }

  static ThemeData dark({bool highContrast = false}) {
    final tokens = highContrast
        ? SwitchControlColors.darkHighContrast
        : SwitchControlColors.dark;
    return _buildTheme(brightness: Brightness.dark, tokens: tokens, highContrast: highContrast);
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required SwitchControlColors tokens,
    required bool highContrast,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.purple,
      onPrimary: isDark ? const Color(0xFF0B0720) : Colors.white,
      primaryContainer: tokens.purpleSoft,
      onPrimaryContainer: tokens.textPrimary,
      secondary: isDark ? tokens.purpleBright : tokens.indigo,
      onSecondary: isDark ? const Color(0xFF0B0720) : Colors.white,
      secondaryContainer: tokens.surfaceSubtle,
      onSecondaryContainer: tokens.textPrimary,
      tertiary: isDark ? const Color(0xFF60A5FA) : tokens.navy,
      onTertiary: isDark ? const Color(0xFF061326) : Colors.white,
      error: tokens.error,
      onError: isDark ? const Color(0xFF28060A) : Colors.white,
      surface: tokens.surfaceCard,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.border,
      outlineVariant: tokens.border.withValues(alpha: highContrast ? 1.0 : 0.65),
      surfaceContainerLowest: tokens.surfaceCanvas,
      surfaceContainerLow: tokens.surfaceCard,
      surfaceContainer: tokens.surfaceSubtle,
      surfaceContainerHigh: tokens.surfaceSubtle,
      surfaceContainerHighest: tokens.purpleSoft,
    );

    final baseText =
        (isDark ? Typography.material2021().white : Typography.material2021().black)
            .apply(bodyColor: tokens.textPrimary, displayColor: tokens.textPrimary);

    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.15,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.2,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.25,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.3,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: tokens.textSecondary,
        height: 1.45,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: tokens.textSecondary,
        height: 1.35,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: baseText.labelMedium?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.surfaceCanvas,
      textTheme: textTheme,
      extensions: [tokens],
      dividerColor: tokens.border,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.textPrimary,
        titleTextStyle: textTheme.titleLarge,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: tokens.surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(
            color: tokens.border,
            width: highContrast ? 1.8 : 1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(minTouchTarget, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          foregroundColor: tokens.textPrimary,
          side: BorderSide(color: tokens.border, width: highContrast ? 1.8 : 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTarget, 44),
          foregroundColor: tokens.purple,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceCard,
        selectedColor: tokens.purpleSoft,
        side: BorderSide(color: tokens.border, width: highContrast ? 1.6 : 1),
        labelStyle: textTheme.labelMedium?.copyWith(color: tokens.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return isDark ? tokens.textSecondary : const Color(0xFFFFFFFF);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.purple;
          return isDark ? tokens.surfaceSubtle : const Color(0xFFCBD5E1);
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (highContrast) return tokens.textPrimary;
          return Colors.transparent;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: tokens.purple,
        inactiveTrackColor: tokens.purpleSoft,
        thumbColor: tokens.purple,
        overlayColor: tokens.purple.withValues(alpha: 0.16),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 11),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surfaceCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.purpleSoft,
        height: 74,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: tokens.purple, size: 22);
          }
          return IconThemeData(color: tokens.textSecondary, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: tokens.purple,
              fontWeight: FontWeight.w700,
            );
          }
          return textTheme.labelMedium?.copyWith(color: tokens.textSecondary);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(
            color: tokens.border,
            width: highContrast ? 1.6 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: tokens.purple, width: 2.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? tokens.surfaceSubtle : tokens.navy,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surfaceCard,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radiusXl)),
        ),
        showDragHandle: true,
      ),
    );
  }
}
