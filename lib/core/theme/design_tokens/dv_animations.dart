import 'package:flutter/animation.dart';

/// Do Verify Design System Animation Tokens
class DvAnimations {
  DvAnimations._();

  // ============================================
  // DURATIONS
  // ============================================

  /// 150ms - Toggles, micro interactions
  static const Duration fast = Duration(milliseconds: 150);

  /// 250ms - Standard transitions
  static const Duration base = Duration(milliseconds: 250);

  /// 350ms - Sheet open, progress animations
  static const Duration slow = Duration(milliseconds: 350);

  // ============================================
  // EASING CURVES
  // ============================================

  /// Most transitions - smooth deceleration
  /// cubic-bezier(0, 0, 0.2, 1)
  static const Curve easeOut = Curves.easeOut;

  /// Toggle bounce effect
  /// cubic-bezier(0.34, 1.56, 0.64, 1)
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1);

  /// Sheet slide, symmetric motion
  /// cubic-bezier(0.4, 0, 0.2, 1)
  static const Curve easeInOut = Curves.easeInOut;

  /// Fast start, slow end
  static const Curve easeOutCubic = Curves.easeOutCubic;

  /// Slow start, fast end (for entering elements)
  static const Curve easeInCubic = Curves.easeInCubic;
}
