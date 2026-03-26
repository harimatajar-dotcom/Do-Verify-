import 'package:flutter/material.dart';

/// App color constants for Do Verify
/// Emerald and White Theme - Based on Do Verify Mobile Design System v1.0
class AppColors {
  AppColors._();

  // ============================================
  // PRIMARY COLORS - EMERALD
  // ============================================
  static const Color primary = Color(0xFF10B981);      // emerald-500
  static const Color primaryLight = Color(0xFF34D399); // emerald-400
  static const Color primaryDark = Color(0xFF059669);  // emerald-600

  // ============================================
  // SECONDARY COLORS - SLATE
  // ============================================
  static const Color secondary = Color(0xFF64748B);    // slate-500
  static const Color secondaryLight = Color(0xFF94A3B8); // slate-400
  static const Color secondaryDark = Color(0xFF475569);  // slate-600

  // ============================================
  // ACCENT COLORS
  // ============================================
  static const Color terracotta = Color(0xFFF97316);
  static const Color terracottaLight = Color(0xFFFB923C);
  static const Color terracottaDark = Color(0xFFEA580C);

  static const Color olive = Color(0xFF22C55E);
  static const Color oliveLight = Color(0xFF4ADE80);
  static const Color oliveDark = Color(0xFF16A34A);

  // ============================================
  // LIGHT THEME COLORS
  // ============================================
  static const Color lightBackground = Color(0xFFF8FAFC); // slate-50 / canvas
  static const Color lightSurface = Color(0xFFFFFFFF);    // white / base
  static const Color lightCard = Color(0xFFFFFFFF);       // white / raised
  static const Color lightCream = Color(0xFFF1F5F9);      // slate-100 / sunken

  // ============================================
  // DARK THEME COLORS
  // ============================================
  static const Color darkBackground = Color(0xFF0A0F1A); // canvas dark
  static const Color darkSurface = Color(0xFF111827);    // base dark
  static const Color darkCard = Color(0xFF1E293B);       // raised dark (slate-800)
  static const Color darkCream = Color(0xFF0F172A);      // sunken dark (slate-900)

  // ============================================
  // TEXT COLORS - LIGHT MODE
  // ============================================
  static const Color lightTextPrimary = Color(0xFF0F172A);   // slate-900
  static const Color lightTextSecondary = Color(0xFF475569); // slate-600
  static const Color lightTextMuted = Color(0xFF94A3B8);     // slate-400

  // ============================================
  // TEXT COLORS - DARK MODE
  // ============================================
  static const Color darkTextPrimary = Color(0xFFF1F5F9);    // slate-100
  static const Color darkTextSecondary = Color(0xFF94A3B8);  // slate-400
  static const Color darkTextMuted = Color(0xFF64748B);      // slate-500

  // ============================================
  // GRAY SCALE (SLATE)
  // ============================================
  static const Color gray100 = Color(0xFFF1F5F9); // slate-100
  static const Color gray200 = Color(0xFFE2E8F0); // slate-200
  static const Color gray300 = Color(0xFFCBD5E1); // slate-300
  static const Color gray400 = Color(0xFF94A3B8); // slate-400
  static const Color gray500 = Color(0xFF64748B); // slate-500
  static const Color gray600 = Color(0xFF475569); // slate-600
  static const Color gray700 = Color(0xFF334155); // slate-700
  static const Color gray800 = Color(0xFF1E293B); // slate-800
  static const Color gray900 = Color(0xFF0F172A); // slate-900

  // ============================================
  // STATUS COLORS
  // ============================================
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color error = Color(0xFFF43F5E);   // rose-500
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color info = Color(0xFF0EA5E9);    // sky-500

  // Status Background Colors - Light
  static const Color successBgLight = Color(0xFFECFDF5); // emerald-50
  static const Color errorBgLight = Color(0xFFFFF1F2);   // rose-50
  static const Color warningBgLight = Color(0xFFFFFBEB); // amber-50
  static const Color infoBgLight = Color(0xFFF0F9FF);    // sky-50

  // Status Background Colors - Dark
  static const Color successBgDark = Color(0xFF064E3B); // emerald-900
  static const Color errorBgDark = Color(0xFF881337);
  static const Color warningBgDark = Color(0xFF78350F);
  static const Color infoBgDark = Color(0xFF0C4A6E);

  // Status Text Colors - Light
  static const Color successTextLight = Color(0xFF047857); // emerald-700
  static const Color errorTextLight = Color(0xFFBE123C);   // rose-700
  static const Color warningTextLight = Color(0xFFB45309); // amber-700
  static const Color infoTextLight = Color(0xFF0369A1);    // sky-700

  // Status Text Colors - Dark
  static const Color successTextDark = Color(0xFF6EE7B7);
  static const Color errorTextDark = Color(0xFFFECDD3);
  static const Color warningTextDark = Color(0xFFFDE68A);
  static const Color infoTextDark = Color(0xFFBAE6FD);

  // ============================================
  // CATEGORY COLORS
  // ============================================
  static const Color categoryWork = primary;
  static const Color categoryPersonal = terracotta;
  static const Color categoryDev = olive;
  static const Color categoryHealth = secondary;

  // Category Background Colors (Light)
  static Color categoryWorkBgLight = primary.withAlpha(31);
  static Color categoryPersonalBgLight = terracotta.withAlpha(31);
  static Color categoryDevBgLight = olive.withAlpha(31);
  static Color categoryHealthBgLight = secondary.withAlpha(31);

  // Category Background Colors (Dark)
  static Color categoryWorkBgDark = primary.withAlpha(51);
  static Color categoryPersonalBgDark = terracotta.withAlpha(51);
  static Color categoryDevBgDark = olive.withAlpha(51);
  static Color categoryHealthBgDark = secondary.withAlpha(51);

  // Category Foreground Colors
  static const Color workForeground = primary;
  static const Color personalForeground = terracotta;
  static const Color devForeground = olive;
  static const Color healthForeground = secondary;

  // Alias colors for simpler access
  static Color get workBgLight => categoryWorkBgLight;
  static Color get workBgDark => categoryWorkBgDark;
  static Color get personalBgLight => categoryPersonalBgLight;
  static Color get personalBgDark => categoryPersonalBgDark;
  static Color get devBgLight => categoryDevBgLight;
  static Color get devBgDark => categoryDevBgDark;
  static Color get healthBgLight => categoryHealthBgLight;
  static Color get healthBgDark => categoryHealthBgDark;

  // ============================================
  // SHADOW COLORS
  // ============================================
  static Color shadowLight = const Color(0xFF1E293B).withAlpha(20);
  static Color shadowDark = Colors.black.withAlpha(102);

  // ============================================
  // BORDER COLORS
  // ============================================
  static const Color lightBorder = Color(0xFFE2E8F0); // slate-200
  static const Color darkBorder = Color(0xFF1E293B);  // slate-800

  // ============================================
  // EMERALD PALETTE (NEW - for direct access)
  // ============================================
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald400 = Color(0xFF34D399);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald900 = Color(0xFF064E3B);
}
