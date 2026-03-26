import 'package:flutter/material.dart';

/// Do Verify Design System Border Radius
class DvRadius {
  DvRadius._();

  // Raw values
  static const double smValue = 4.0;
  static const double mdValue = 8.0;
  static const double lgValue = 12.0;
  static const double xlValue = 16.0;
  static const double xl2Value = 20.0;
  static const double fullValue = 9999.0;

  /// 4px - Small elements, priority dots
  static const BorderRadius sm = BorderRadius.all(Radius.circular(4));

  /// 8px - List row icons, small cards
  static const BorderRadius md = BorderRadius.all(Radius.circular(8));

  /// 12px - Code blocks, gesture icons
  static const BorderRadius lg = BorderRadius.all(Radius.circular(12));

  /// 16px - Cards, buttons, list sections
  static const BorderRadius xl = BorderRadius.all(Radius.circular(16));

  /// 20px - Bottom sheets (top corners)
  static const BorderRadius xl2 = BorderRadius.all(Radius.circular(20));

  /// 9999px - Pills, avatars, toggles, FABs
  static const BorderRadius full = BorderRadius.all(Radius.circular(9999));

  // Top-only variants for sheets
  static const BorderRadius xl2Top = BorderRadius.only(
    topLeft: Radius.circular(20),
    topRight: Radius.circular(20),
  );

  // Circular variants
  static const Radius circularSm = Radius.circular(4);
  static const Radius circularMd = Radius.circular(8);
  static const Radius circularLg = Radius.circular(12);
  static const Radius circularXl = Radius.circular(16);
  static const Radius circularXl2 = Radius.circular(20);
  static const Radius circularFull = Radius.circular(9999);
}
