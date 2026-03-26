import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens/dv_colors.dart';
import 'design_tokens/dv_radius.dart';

/// Dark theme configuration - Do Verify Design System v1.0
class DarkTheme {
  DarkTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: DvColors.emerald500,
        scaffoldBackgroundColor: DvColors.darkSurfaceCanvas,

        // Color Scheme - Emerald based (Dark)
        colorScheme: const ColorScheme.dark(
          primary: DvColors.emerald500,
          onPrimary: Colors.white,
          secondary: DvColors.slate400,
          onSecondary: Colors.white,
          surface: DvColors.darkSurfaceBase,
          onSurface: DvColors.darkTextPrimary,
          error: DvColors.rose500,
          onError: Colors.white,
          outline: DvColors.darkBorderDefault,
        ),

        // AppBar Theme
        appBarTheme: AppBarTheme(
          backgroundColor: DvColors.darkSurfaceCanvas,
          foregroundColor: DvColors.darkTextPrimary,
          elevation: 0,
          centerTitle: false,
          toolbarHeight: 44,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.darkTextPrimary,
          ),
        ),

        // Card Theme
        cardTheme: CardThemeData(
          color: DvColors.darkSurfaceRaised,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: DvRadius.xl,
          ),
        ),

        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: DvColors.darkSurfaceBase,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.darkBorderDefault, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.darkBorderDefault, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: DvRadius.xl,
            borderSide: const BorderSide(color: DvColors.emerald500, width: 1.5),
          ),
          hintStyle: GoogleFonts.inter(
            color: DvColors.darkTextTertiary,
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
            foregroundColor: DvColors.emerald400,
            textStyle: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Chip Theme
        chipTheme: ChipThemeData(
          backgroundColor: DvColors.darkSurfaceSunken,
          selectedColor: DvColors.emerald500,
          disabledColor: DvColors.slate700,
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
          backgroundColor: DvColors.darkSurfaceBase,
          selectedItemColor: DvColors.emerald500,
          unselectedItemColor: DvColors.darkTextTertiary,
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
          backgroundColor: DvColors.darkSurfaceBase,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
        ),

        // Divider Theme
        dividerTheme: const DividerThemeData(
          color: DvColors.darkBorderDefault,
          thickness: 1,
        ),

        // Checkbox Theme
        checkboxTheme: CheckboxThemeData(
          shape: const CircleBorder(),
          side: const BorderSide(color: DvColors.darkBorderStrong, width: 2),
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return DvColors.emerald500;
            }
            return Colors.transparent;
          }),
        ),

        // Text Theme - Inter font (Dark)
        textTheme: TextTheme(
          displayLarge: GoogleFonts.inter(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.03 * 34,
            color: DvColors.darkTextPrimary,
          ),
          displayMedium: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.02 * 28,
            color: DvColors.darkTextPrimary,
          ),
          displaySmall: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.02 * 24,
            color: DvColors.darkTextPrimary,
          ),
          headlineLarge: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: DvColors.darkTextPrimary,
          ),
          headlineMedium: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: DvColors.darkTextPrimary,
          ),
          headlineSmall: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.darkTextPrimary,
          ),
          titleLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: DvColors.darkTextPrimary,
          ),
          titleMedium: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: DvColors.darkTextPrimary,
          ),
          titleSmall: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: DvColors.darkTextPrimary,
          ),
          bodyLarge: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: DvColors.darkTextPrimary,
          ),
          bodyMedium: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: DvColors.darkTextPrimary,
          ),
          bodySmall: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: DvColors.darkTextSecondary,
          ),
          labelLarge: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.06 * 11,
            color: DvColors.darkTextTertiary,
          ),
          labelMedium: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: DvColors.darkTextTertiary,
          ),
          labelSmall: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: DvColors.darkTextTertiary,
          ),
        ),
      );
}
