import 'package:flutter/material.dart';

/// Design tokens extracted from the Stitch project "Portail Public CGMA".
/// Tailwind config: colors, radii, spacing, typography (Mulish / Instrument
/// Sans / Source Code Pro).
abstract final class CgmaColors {
  // Brand & semantic colors.
  static const primary = Color(0xFF004526);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF1B5E3A);
  static const onPrimaryContainer = Color(0xFF92D5A8);

  static const secondary = Color(0xFF845400);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFEB64F);
  static const onSecondaryContainer = Color(0xFF714800);

  static const tertiary = Color(0xFF662731);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF823D47);
  static const onTertiaryContainer = Color(0xFFFFB2BA);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Light surfaces.
  static const background = Color(0xFFF8FAF4);
  static const onBackground = Color(0xFF191C19);
  static const surface = Color(0xFFF8FAF4);
  static const surfaceDim = Color(0xFFD8DBD5);
  static const surfaceBright = Color(0xFFF8FAF4);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF2F4EF);
  static const surfaceContainer = Color(0xFFECEFE9);
  static const surfaceContainerHigh = Color(0xFFE6E9E3);
  static const surfaceContainerHighest = Color(0xFFE1E3DE);
  static const onSurface = Color(0xFF191C19);
  static const surfaceVariant = Color(0xFFDCE5DB);
  static const onSurfaceVariant = Color(0xFF404942);
  static const outline = Color(0xFF707971);
  static const outlineVariant = Color(0xFFC0C9BF);
  static const inverseSurface = Color(0xFF2E312E);
  static const inverseOnSurface = Color(0xFFEFF2EC);
  static const inversePrimary = Color(0xFF92D5A8);

  // Status colors.
  static const success = Color(0xFF1B6B3A);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFD3F2DD);
  static const onSuccessContainer = Color(0xFF063D1C);
  static const warning = Color(0xFF9A5B00);
  static const onWarning = Color(0xFFFFFFFF);
  static const warningContainer = Color(0xFFFFE4BA);
  static const onWarningContainer = Color(0xFF472800);

  // Technical / info tones used in charts, dark panels and maps.
  static const info = Color(0xFF1D4F7A);
  static const infoContainer = Color(0xFFD6E8F7);
  static const teal = Color(0xFF0F6B63);
  static const tealContainer = Color(0xFFCDEFEA);
  static const plum = Color(0xFF5B3A7A);
  static const plumContainer = Color(0xFFEADCF6);
}

abstract final class CgmaSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const section = 48.0;
  static const pageMargin = 24.0;
  static const pageMarginMobile = 16.0;
  static const maxContentWidth = 1280.0;
}

abstract final class CgmaRadius {
  static const sm = 4.0;
  static const base = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const full = 999.0;
}

abstract final class CgmaFonts {
  static const display = 'Mulish';
  static const body = 'Instrument Sans';
  static const mono = 'Source Code Pro';
}

/// Typography scale from the Stitch config (fontSize / lineHeight / weight).
abstract final class AppText {
  static const displayLg = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 44,
    height: 52 / 44,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: CgmaColors.onSurface,
  );
  static const displayLgMobile = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.25,
    color: CgmaColors.onSurface,
  );
  static const headlineXl = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: CgmaColors.onSurface,
  );
  static const headlineLg = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    color: CgmaColors.onSurface,
  );
  static const headlineLgMobile = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 26,
    height: 34 / 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.25,
    color: CgmaColors.onSurface,
  );
  static const headlineMd = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    color: CgmaColors.onSurface,
  );
  static const titleLg = TextStyle(
    fontFamily: CgmaFonts.display,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: FontWeight.w700,
    color: CgmaColors.onSurface,
  );
  static const titleMd = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: CgmaColors.onSurface,
  );
  static const bodyLg = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: CgmaColors.onSurface,
  );
  static const bodyMd = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
    color: CgmaColors.onSurface,
  );
  static const bodySm = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 12.5,
    height: 18 / 12.5,
    fontWeight: FontWeight.w400,
    color: CgmaColors.onSurface,
  );
  static const labelLg = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    color: CgmaColors.onSurface,
  );
  static const labelMd = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: CgmaColors.onSurface,
  );
  static const labelSm = TextStyle(
    fontFamily: CgmaFonts.body,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: CgmaColors.onSurface,
  );
  static const monoMd = TextStyle(
    fontFamily: CgmaFonts.mono,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    color: CgmaColors.onSurface,
  );
}
