import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens/dv_colors.dart';
import 'design_tokens/dv_radius.dart';

/// Light theme configuration - Do Verify Design System v1.0
class LightTheme {
  LightTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: DvColors.emerald500,
        scaffoldBackgroundColor: DvColors.surfaceCanvas,

        // Color Scheme - Emerald based
        colorScheme: const ColorScheme.light(
          primary: DvColors.emerald500,
          onPrimary: Colors.white,
          secondary: DvColors.slate600,
          onSecondary: Colors.white,
          surface: DvColors.surfaceBase,
          onSurface: DvColors.textPrimary,
          error: DvColors.rose500,
          onError: Colors.white,
          outline: DvColors.borderDefault,
        ),

        // AppBar Theme
        appBarTheme: AppBarTheme(
          backgroundColor: DvColors.surfaceBase,
          foregroundColor: DvColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          toolbarHeight: 44,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.textPrimary,
          ),
        ),

        // Card Theme
        cardTheme: CardThemeData(
          color: DvColors.surfaceBase,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: DvRadius.xl,
          ),
        ),

        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: DvColors.surfaceBase,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.borderDefault, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.borderDefault, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.emerald500, width: 1.5),
          ),
          hintStyle: GoogleFonts.inter(
            color: DvColors.textTertiary,
            fontSize: 15,
          ),
        ),

        // Elevated Button Theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: DvColors.emerald500,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(double.infinity, 54),
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: DvRadius.xl,
            ),
            textStyle: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        // Text Button Theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: DvColors.emerald600,
            textStyle: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Chip Theme
        chipTheme: ChipThemeData(
          backgroundColor: DvColors.surfaceSunken,
          selectedColor: DvColors.emerald500,
          disabledColor: DvColors.slate200,
          labelStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: DvRadius.full,
          ),
        ),

        // Bottom Navigation Bar Theme
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: DvColors.surfaceBase,
          selectedItemColor: DvColors.emerald500,
          unselectedItemColor: DvColors.textTertiary,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),

        // Bottom Sheet Theme
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: DvColors.surfaceBase,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
        ),

        // Divider Theme
        dividerTheme: const DividerThemeData(
          color: DvColors.borderDefault,
          thickness: 1,
        ),

        // Checkbox Theme
        checkboxTheme: CheckboxThemeData(
          shape: const CircleBorder(),
          side: const BorderSide(color: DvColors.borderStrong, width: 2),
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return DvColors.emerald500;
            }
            return Colors.transparent;
          }),
        ),

        // Text Theme - Inter font
        textTheme: TextTheme(
          displayLarge: GoogleFonts.inter(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.03 * 34,
            color: DvColors.textPrimary,
          ),
          displayMedium: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.02 * 28,
            color: DvColors.textPrimary,
          ),
          displaySmall: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.02 * 24,
            color: DvColors.textPrimary,
          ),
          headlineLarge: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: DvColors.textPrimary,
          ),
          headlineMedium: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: DvColors.textPrimary,
          ),
          headlineSmall: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.textPrimary,
          ),
          titleLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.textPrimary,
          ),
          titleMedium: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: DvColors.textPrimary,
          ),
          titleSmall: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: DvColors.textPrimary,
          ),
          bodyLarge: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: DvColors.textPrimary,
          ),
          bodyMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: DvColors.textPrimary,
          ),
          bodySmall: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: DvColors.textSecondary,
          ),
          labelLarge: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.06 * 11,
            color: DvColors.textTertiary,
          ),
          labelMedium: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: DvColors.textTertiary,
          ),
          labelSmall: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: DvColors.textTertiary,
          ),
        ),
      );
}
