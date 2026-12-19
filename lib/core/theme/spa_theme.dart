import 'package:material_ui/material_ui.dart';
import 'spa_colors.dart';
import 'spa_spacing.dart';
import 'spa_typography.dart';

abstract final class SpaTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.light(
      primary: SpaColors.goldPrimary,
      onPrimary: SpaColors.textOnGold,
      primaryContainer: SpaColors.goldSoft,
      onPrimaryContainer: SpaColors.textPrimary,
      secondary: SpaColors.goldDeep,
      onSecondary: SpaColors.textOnGold,
      surface: SpaColors.cardSurface,
      onSurface: SpaColors.textPrimary,
      surfaceContainerHighest: SpaColors.surfaceWarm,
      error: SpaColors.error,
      onError: Colors.white,
      outline: SpaColors.goldBorder,
      outlineVariant: SpaColors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: SpaTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SpaColors.backgroundCream,
      textTheme: SpaTypography.textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: SpaColors.backgroundCream,
        foregroundColor: SpaColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: SpaTypography.screenTitle.copyWith(fontSize: 18),
        iconTheme: const IconThemeData(color: SpaColors.textPrimary, size: 22),
      ),
      dividerTheme: const DividerThemeData(
        color: SpaColors.divider,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: SpaColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusLg),
          side: const BorderSide(color: SpaColors.goldBorder, width: 0.9),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SpaColors.cardSurface,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: SpaTypography.bodySecondary.copyWith(
          color: SpaColors.textMuted,
        ),
        labelStyle: SpaTypography.bodySecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          borderSide: const BorderSide(color: SpaColors.goldBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          borderSide: const BorderSide(color: SpaColors.goldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          borderSide:
              const BorderSide(color: SpaColors.goldPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          borderSide: const BorderSide(color: SpaColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
          borderSide: const BorderSide(color: SpaColors.error, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SpaColors.textPrimary,
        contentTextStyle: SpaTypography.body.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusMd),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: SpaColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: SpaColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SpaSpacing.radiusLg),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return SpaColors.cardSurface;
          }
          return SpaColors.neutral;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return SpaColors.goldPrimary;
          }
          return SpaColors.neutralBg;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return SpaColors.goldDeep;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(SpaColors.textOnGold),
        side: const BorderSide(color: SpaColors.goldPrimary, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return SpaColors.goldDeep;
          }
          return SpaColors.textSecondary;
        }),
      ),
    );
  }
}
