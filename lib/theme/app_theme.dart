import 'package:flutter/material.dart';

import 'tokens.dart';

/// Material 3 theme wired to the CGMA design tokens.
abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: CgmaColors.primary,
      onPrimary: CgmaColors.onPrimary,
      primaryContainer: CgmaColors.primaryContainer,
      onPrimaryContainer: CgmaColors.onPrimaryContainer,
      secondary: CgmaColors.secondary,
      onSecondary: CgmaColors.onSecondary,
      secondaryContainer: CgmaColors.secondaryContainer,
      onSecondaryContainer: CgmaColors.onSecondaryContainer,
      tertiary: CgmaColors.tertiary,
      onTertiary: CgmaColors.onTertiary,
      tertiaryContainer: CgmaColors.tertiaryContainer,
      onTertiaryContainer: CgmaColors.onTertiaryContainer,
      error: CgmaColors.error,
      onError: CgmaColors.onError,
      errorContainer: CgmaColors.errorContainer,
      onErrorContainer: CgmaColors.onErrorContainer,
      surface: CgmaColors.surface,
      onSurface: CgmaColors.onSurface,
      surfaceDim: CgmaColors.surfaceDim,
      surfaceBright: CgmaColors.surfaceBright,
      surfaceContainerLowest: CgmaColors.surfaceContainerLowest,
      surfaceContainerLow: CgmaColors.surfaceContainerLow,
      surfaceContainer: CgmaColors.surfaceContainer,
      surfaceContainerHigh: CgmaColors.surfaceContainerHigh,
      surfaceContainerHighest: CgmaColors.surfaceContainerHighest,
      onSurfaceVariant: CgmaColors.onSurfaceVariant,
      outline: CgmaColors.outline,
      outlineVariant: CgmaColors.outlineVariant,
      inverseSurface: CgmaColors.inverseSurface,
      onInverseSurface: CgmaColors.inverseOnSurface,
      inversePrimary: CgmaColors.inversePrimary,
      surfaceTint: CgmaColors.primary,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: CgmaColors.background,
      fontFamily: CgmaFonts.body,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: CgmaFonts.body,
        bodyColor: CgmaColors.onSurface,
        displayColor: CgmaColors.onSurface,
      ),
      dividerTheme: const DividerThemeData(
        color: CgmaColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: CgmaColors.onSurfaceVariant, size: 20),
      drawerTheme: const DrawerThemeData(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(CgmaColors.outline.withValues(alpha: 0.45)),
        radius: const Radius.circular(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CgmaColors.surfaceContainerLowest,
        isDense: true,
        hintStyle: AppText.bodyMd.copyWith(color: CgmaColors.outline),
        labelStyle: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          borderSide: const BorderSide(color: CgmaColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          borderSide: const BorderSide(color: CgmaColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          borderSide: const BorderSide(color: CgmaColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CgmaRadius.base),
          borderSide: const BorderSide(color: CgmaColors.error),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CgmaColors.inverseSurface,
        contentTextStyle: AppText.bodyMd.copyWith(color: CgmaColors.inverseOnSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.base)),
        insetPadding: const EdgeInsets.all(16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CgmaRadius.lg)),
        titleTextStyle: AppText.titleLg,
        contentTextStyle: AppText.bodyMd.copyWith(color: CgmaColors.onSurfaceVariant),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CgmaColors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: CgmaColors.inverseSurface,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: AppText.labelSm.copyWith(color: CgmaColors.inverseOnSurface),
      ),
    );
  }
}
