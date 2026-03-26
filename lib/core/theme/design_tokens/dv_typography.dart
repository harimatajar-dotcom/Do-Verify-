import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dv_colors.dart';

/// Do Verify Design System Typography
/// Font families: Inter (all text) + JetBrains Mono (code)
class DvTypography {
  DvTypography._();

  // Font families
  static String get fontFamily => 'Inter';
  static String get monoFontFamily => 'JetBrains Mono';

  // ============================================
  // TEXT STYLES
  // ============================================

  /// Hero title - 34px, w800, -0.03em
  static TextStyle titleHero({Color? color}) => GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.03 * 34,
        color: color ?? DvColors.textPrimary,
      );

  /// Title 1 - 28px, w700, -0.02em (Section headers)
  static TextStyle title1({Color? color}) => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.02 * 28,
        color: color ?? DvColors.textPrimary,
      );

  /// Title 2 - 24px, w700, -0.02em (Subsection headers)
  static TextStyle title2({Color? color}) => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.02 * 24,
        color: color ?? DvColors.textPrimary,
      );

  /// Title 3 / Nav - 16px, w700 (Navigation bar title)
  static TextStyle title3({Color? color}) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: color ?? DvColors.textPrimary,
      );

  /// Body Large / List - 15px, w500 (List item titles)
  static TextStyle bodyLarge({Color? color}) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: color ?? DvColors.textPrimary,
      );

  /// Body - 14px, w400 (Default body text)
  static TextStyle body({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color ?? DvColors.textPrimary,
      );

  /// Caption / Meta - 12px, w400 (Due dates, metadata)
  static TextStyle caption({Color? color}) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? DvColors.textSecondary,
      );

  /// Label / Overline - 11px, w600, 0.06em uppercase (Section headers)
  static TextStyle label({Color? color}) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.06 * 11,
        color: color ?? DvColors.textTertiary,
      );

  /// Tab Label - 10px, w600 (Tab bar labels)
  static TextStyle tabLabel({Color? color}) => GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: color ?? DvColors.textTertiary,
      );

  /// Mono / Token - 12px, w400 (Code, IDs)
  static TextStyle mono({Color? color}) => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? DvColors.textPrimary,
      );

  // ============================================
  // BUTTON TEXT STYLES
  // ============================================

  static TextStyle buttonSmall({Color? color}) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color ?? DvColors.white,
      );

  static TextStyle buttonMedium({Color? color}) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? DvColors.white,
      );

  static TextStyle buttonLarge({Color? color}) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: color ?? DvColors.white,
      );

  // ============================================
  // MATERIAL TEXT THEME
  // ============================================

  static TextTheme get textTheme => TextTheme(
        displayLarge: titleHero(),
        displayMedium: title1(),
        displaySmall: title2(),
        headlineLarge: title1(),
        headlineMedium: title2(),
        headlineSmall: title3(),
        titleLarge: title3(),
        titleMedium: bodyLarge(),
        titleSmall: body(),
        bodyLarge: bodyLarge(),
        bodyMedium: body(),
        bodySmall: caption(),
        labelLarge: label(),
        labelMedium: tabLabel(),
        labelSmall: tabLabel(),
      );

  static TextTheme get darkTextTheme => TextTheme(
        displayLarge: titleHero(color: DvColors.darkTextPrimary),
        displayMedium: title1(color: DvColors.darkTextPrimary),
        displaySmall: title2(color: DvColors.darkTextPrimary),
        headlineLarge: title1(color: DvColors.darkTextPrimary),
        headlineMedium: title2(color: DvColors.darkTextPrimary),
        headlineSmall: title3(color: DvColors.darkTextPrimary),
        titleLarge: title3(color: DvColors.darkTextPrimary),
        titleMedium: bodyLarge(color: DvColors.darkTextPrimary),
        titleSmall: body(color: DvColors.darkTextPrimary),
        bodyLarge: bodyLarge(color: DvColors.darkTextPrimary),
        bodyMedium: body(color: DvColors.darkTextPrimary),
        bodySmall: caption(color: DvColors.darkTextSecondary),
        labelLarge: label(color: DvColors.darkTextTertiary),
        labelMedium: tabLabel(color: DvColors.darkTextTertiary),
        labelSmall: tabLabel(color: DvColors.darkTextTertiary),
      );
}
