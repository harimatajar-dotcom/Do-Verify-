import 'package:flutter/material.dart';

/// Do Verify Design System Shadows
class DvShadows {
  DvShadows._();

  // ============================================
  // LIGHT MODE SHADOWS
  // ============================================

  /// Cards, tables - subtle elevation
  static const List<BoxShadow> xs = [
    BoxShadow(
      color: Color(0x0F000000), // 6% opacity
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  /// Toggle knob - small depth
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x14000000), // 8% opacity
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  /// Card hover - medium elevation
  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A000000), // 10% opacity
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
  ];

  /// FAB, snackbar - high elevation
  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x1F000000), // 12% opacity
      offset: Offset(0, 8),
      blurRadius: 32,
    ),
  ];

  /// Bottom sheet - upward shadow
  static const List<BoxShadow> sheet = [
    BoxShadow(
      color: Color(0x1A000000), // 10% opacity
      offset: Offset(0, -4),
      blurRadius: 24,
    ),
  ];

  // ============================================
  // DARK MODE SHADOWS
  // ============================================

  static const List<BoxShadow> darkXs = [
    BoxShadow(
      color: Color(0x33000000), // 20% opacity
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
  ];

  static const List<BoxShadow> darkSm = [
    BoxShadow(
      color: Color(0x40000000), // 25% opacity
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  static const List<BoxShadow> darkMd = [
    BoxShadow(
      color: Color(0x4D000000), // 30% opacity
      offset: Offset(0, 4),
      blurRadius: 16,
    ),
  ];

  static const List<BoxShadow> darkLg = [
    BoxShadow(
      color: Color(0x59000000), // 35% opacity
      offset: Offset(0, 8),
      blurRadius: 32,
    ),
  ];

  static const List<BoxShadow> darkSheet = [
    BoxShadow(
      color: Color(0x66000000), // 40% opacity
      offset: Offset(0, -4),
      blurRadius: 24,
    ),
  ];

  // ============================================
  // ACCENT SHADOWS (for FAB, CTA buttons)
  // ============================================

  /// Emerald accent shadow for primary buttons
  static List<BoxShadow> accentShadow({double opacity = 0.3}) => [
        BoxShadow(
          color: const Color(0xFF10B981).withOpacity(opacity),
          offset: const Offset(0, 4),
          blurRadius: 16,
        ),
      ];

  /// Emerald accent shadow for FAB
  static List<BoxShadow> fabShadow({double opacity = 0.4}) => [
        BoxShadow(
          color: const Color(0xFF10B981).withOpacity(opacity),
          offset: const Offset(0, 4),
          blurRadius: 16,
        ),
      ];
}
