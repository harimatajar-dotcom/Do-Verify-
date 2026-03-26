import 'package:flutter/material.dart';

/// Do Verify Design System Colors
/// Based on Do Verify Mobile Design System v1.0
class DvColors {
  DvColors._();

  // ============================================
  // PRIMITIVE PALETTE
  // ============================================

  // Emerald (Primary)
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald500 = Color(0xFF10B981); // Core accent
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald900 = Color(0xFF064E3B);

  // Slate (Neutrals)
  static const Color white = Color(0xFFFFFFFF);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Sky (Info)
  static const Color sky50 = Color(0xFFF0F9FF);
  static const Color sky100 = Color(0xFFE0F2FE);
  static const Color sky500 = Color(0xFF0EA5E9);
  static const Color sky700 = Color(0xFF0369A1);

  // Amber (Warning)
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color amber700 = Color(0xFFB45309);

  // Rose (Danger)
  static const Color rose50 = Color(0xFFFFF1F2);
  static const Color rose200 = Color(0xFFFECDD3);
  static const Color rose500 = Color(0xFFF43F5E);
  static const Color rose700 = Color(0xFFBE123C);

  // Violet (Accent)
  static const Color violet100 = Color(0xFFEDE9FE);
  static const Color violet500 = Color(0xFF8B5CF6);
  static const Color violet600 = Color(0xFF7C3AED);

  // ============================================
  // SEMANTIC TOKENS - LIGHT MODE
  // ============================================

  // Core Accent
  static const Color coreAccent = emerald500;
  static const Color coreAccentHover = emerald600;
  static const Color coreAccentLight = emerald50;
  static const Color coreAccentMuted = emerald100;

  // Text - Light
  static const Color textPrimary = slate900;
  static const Color textSecondary = slate600;
  static const Color textTertiary = slate400;
  static const Color textDisabled = slate300;
  static const Color textInverse = white;
  static const Color textAccent = emerald600;

  // Surface - Light
  static const Color surfaceCanvas = slate50;
  static const Color surfaceBase = white;
  static const Color surfaceRaised = white;
  static const Color surfaceSunken = slate100;
  static const Color surfaceAccent = emerald50;
  static const Color surfaceInverse = slate900;

  // Border - Light
  static const Color borderDefault = slate200;
  static const Color borderStrong = slate300;
  static const Color borderFocus = emerald500;

  // ============================================
  // SEMANTIC TOKENS - DARK MODE
  // ============================================

  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = slate400;
  static const Color darkTextTertiary = slate500;
  static const Color darkTextInverse = slate900;
  static const Color darkTextAccent = emerald400;

  static const Color darkSurfaceCanvas = Color(0xFF0A0F1A);
  static const Color darkSurfaceBase = Color(0xFF111827);
  static const Color darkSurfaceRaised = slate800;
  static const Color darkSurfaceSunken = slate900;
  static const Color darkSurfaceAccent = emerald900;
  static const Color darkSurfaceInverse = Color(0xFFF1F5F9);

  static const Color darkBorderDefault = slate800;
  static const Color darkBorderStrong = slate700;

  static const Color darkCoreAccentLight = emerald900;
  static const Color darkCoreAccentMuted = Color(0xFF065F46);

  // ============================================
  // STATUS COLORS - LIGHT MODE
  // ============================================

  static const Color successBg = emerald50;
  static const Color successText = emerald700;
  static const Color successIcon = emerald500;

  static const Color infoBg = sky50;
  static const Color infoText = sky700;
  static const Color infoIcon = sky500;

  static const Color warningBg = amber50;
  static const Color warningText = amber700;
  static const Color warningIcon = amber500;

  static const Color dangerBg = rose50;
  static const Color dangerText = rose700;
  static const Color dangerIcon = rose500;

  // ============================================
  // STATUS COLORS - DARK MODE
  // ============================================

  static const Color darkSuccessBg = emerald900;
  static const Color darkSuccessText = Color(0xFF6EE7B7);

  static const Color darkInfoBg = Color(0xFF0C4A6E);
  static const Color darkInfoText = Color(0xFFBAE6FD);

  static const Color darkWarningBg = Color(0xFF78350F);
  static const Color darkWarningText = Color(0xFFFDE68A);

  static const Color darkDangerBg = Color(0xFF881337);
  static const Color darkDangerText = rose200;
}

/// Extension for easy semantic color access based on theme brightness
extension DvColorsExtension on BuildContext {
  DvSemanticColors get dv =>
      DvSemanticColors(Theme.of(this).brightness == Brightness.dark);
}

/// Context-aware semantic color accessor
class DvSemanticColors {
  final bool isDark;

  const DvSemanticColors(this.isDark);

  // Core Accent
  Color get coreAccent => DvColors.coreAccent;
  Color get coreAccentHover =>
      isDark ? DvColors.emerald400 : DvColors.coreAccentHover;
  Color get coreAccentLight =>
      isDark ? DvColors.darkCoreAccentLight : DvColors.coreAccentLight;
  Color get coreAccentMuted =>
      isDark ? DvColors.darkCoreAccentMuted : DvColors.coreAccentMuted;

  // Text
  Color get textPrimary =>
      isDark ? DvColors.darkTextPrimary : DvColors.textPrimary;
  Color get textSecondary =>
      isDark ? DvColors.darkTextSecondary : DvColors.textSecondary;
  Color get textTertiary =>
      isDark ? DvColors.darkTextTertiary : DvColors.textTertiary;
  Color get textDisabled => DvColors.textDisabled;
  Color get textInverse =>
      isDark ? DvColors.darkTextInverse : DvColors.textInverse;
  Color get textAccent =>
      isDark ? DvColors.darkTextAccent : DvColors.textAccent;

  // Surface
  Color get surfaceCanvas =>
      isDark ? DvColors.darkSurfaceCanvas : DvColors.surfaceCanvas;
  Color get surfaceBase =>
      isDark ? DvColors.darkSurfaceBase : DvColors.surfaceBase;
  Color get surfaceRaised =>
      isDark ? DvColors.darkSurfaceRaised : DvColors.surfaceRaised;
  Color get surfaceSunken =>
      isDark ? DvColors.darkSurfaceSunken : DvColors.surfaceSunken;
  Color get surfaceAccent =>
      isDark ? DvColors.darkSurfaceAccent : DvColors.surfaceAccent;
  Color get surfaceInverse =>
      isDark ? DvColors.darkSurfaceInverse : DvColors.surfaceInverse;

  // Border
  Color get borderDefault =>
      isDark ? DvColors.darkBorderDefault : DvColors.borderDefault;
  Color get borderStrong =>
      isDark ? DvColors.darkBorderStrong : DvColors.borderStrong;
  Color get borderFocus => DvColors.borderFocus;

  // Status - Success
  Color get successBg => isDark ? DvColors.darkSuccessBg : DvColors.successBg;
  Color get successText =>
      isDark ? DvColors.darkSuccessText : DvColors.successText;
  Color get successIcon => DvColors.successIcon;

  // Status - Info
  Color get infoBg => isDark ? DvColors.darkInfoBg : DvColors.infoBg;
  Color get infoText => isDark ? DvColors.darkInfoText : DvColors.infoText;
  Color get infoIcon => DvColors.infoIcon;

  // Status - Warning
  Color get warningBg => isDark ? DvColors.darkWarningBg : DvColors.warningBg;
  Color get warningText =>
      isDark ? DvColors.darkWarningText : DvColors.warningText;
  Color get warningIcon => DvColors.warningIcon;

  // Status - Danger
  Color get dangerBg => isDark ? DvColors.darkDangerBg : DvColors.dangerBg;
  Color get dangerText =>
      isDark ? DvColors.darkDangerText : DvColors.dangerText;
  Color get dangerIcon => DvColors.dangerIcon;
}
