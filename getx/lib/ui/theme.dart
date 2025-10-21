import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

// Color Constants
const Color bluishClr = Color(0xFF4e5ae8);
const Color orangeClr = Color(0xCFFF8746);
const Color pinkClr = Color(0xFFff4667);
const Color white = Colors.white;
const primaryClr = bluishClr;
const Color darkGreyClr = Color(0xFF1a1a1a);
const Color darkHeaderClr = Color(0xFF2d2d2d);
const Color darkCardClr = Color(0xFF262626);
const Color darkSurfaceClr = Color(0xFF1f1f1f);

// Enhanced Dark Mode Colors
const Color darkPrimaryClr = Color(0xFF6366f1);
const Color darkSecondaryClr = Color(0xFF8b5cf6);
const Color darkAccentClr = Color(0xFF06b6d4);
const Color darkSuccessClr = Color(0xFF10b981);
const Color darkWarningClr = Color(0xFFf59e0b);
const Color darkErrorClr = Color(0xFFef4444);

// Task Colors with better contrast for dark mode
const List<Color> taskColors = [bluishClr, orangeClr, pinkClr];
const List<Color> darkTaskColors = [
  Color(0xFF6366f1), // Indigo
  Color(0xFF8b5cf6), // Purple
  Color(0xFF06b6d4), // Cyan
  Color(0xFF10b981), // Emerald
  Color(0xFFf59e0b), // Amber
  Color(0xFFef4444), // Red
];

class Themes {
  static ThemeData get lightTheme => ThemeData(
    primaryColor: primaryClr,
    scaffoldBackgroundColor: Colors.white,
    canvasColor: primaryClr,
    brightness: Brightness.light,
    textTheme: TextTheme(
      displayLarge: TextStyle(color: Colors.black87),
      displayMedium: TextStyle(color: Colors.black87),
      displaySmall: TextStyle(color: Colors.black87),
      headlineMedium: TextStyle(color: Colors.black87),
      headlineSmall: TextStyle(color: Colors.black87),
      titleLarge: TextStyle(color: Colors.black87),
      titleMedium: TextStyle(color: Colors.black87),
      titleSmall: TextStyle(color: Colors.black87),
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black87),
      bodySmall: TextStyle(color: Colors.black87),
      labelLarge: TextStyle(color: Colors.black87),
      labelMedium: TextStyle(color: Colors.black87),
      labelSmall: TextStyle(color: Colors.black87),
    ),
    appBarTheme: AppBarTheme(
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      backgroundColor: primaryClr,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: primaryClr),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
  static ThemeData get darkTheme => ThemeData(
    primaryColor: darkPrimaryClr,
    scaffoldBackgroundColor: darkGreyClr,
    canvasColor: darkPrimaryClr,
    brightness: Brightness.dark,

    // Enhanced color scheme for dark theme
    colorScheme: const ColorScheme.dark(
      primary: darkPrimaryClr,
      secondary: darkSecondaryClr,
      tertiary: darkAccentClr,
      surface: darkSurfaceClr,
      background: darkGreyClr,
      error: darkErrorClr,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
      onBackground: Colors.white,
      onError: Colors.white,
    ),

    // Enhanced text theming for dark mode
    textTheme: TextTheme(
      displayLarge: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
      displayMedium: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
      displaySmall: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      headlineMedium: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      headlineSmall: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
      titleLarge: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      titleMedium: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 16),
      titleSmall: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
      bodyLarge: const TextStyle(color: Colors.white, fontSize: 16),
      bodyMedium: const TextStyle(color: Colors.white70, fontSize: 14),
      bodySmall: const TextStyle(color: Colors.white60, fontSize: 12),
      labelLarge: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      labelMedium: const TextStyle(color: Colors.white70, fontSize: 14),
      labelSmall: const TextStyle(color: Colors.white60, fontSize: 12),
    ),
    appBarTheme: const AppBarTheme(
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.white),
      backgroundColor: darkHeaderClr,
      elevation: 0,
    ),
    iconTheme: const IconThemeData(color: Colors.white70),

    // Enhanced card theming with better contrast
    cardTheme: CardThemeData(
      color: darkCardClr,
      elevation: 4,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12, width: 1),
      ),
    ),

    // Enhanced list tile theming
    listTileTheme: ListTileThemeData(
      textColor: Colors.white,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      subtitleTextStyle: const TextStyle(color: Colors.white70, fontSize: 14),
      iconColor: Colors.white70,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      tileColor: darkCardClr,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    // Enhanced dialog theming
    dialogTheme: DialogThemeData(
      backgroundColor: darkCardClr,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      contentTextStyle: const TextStyle(color: Colors.white70, fontSize: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Enhanced input decoration theming
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white30),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white30),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: darkPrimaryClr, width: 2),
      ),
      filled: true,
      fillColor: darkSurfaceClr,
    ),

    // Enhanced button theming
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkPrimaryClr,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),

    // Enhanced floating action button theming
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: darkPrimaryClr,
      foregroundColor: Colors.white,
      elevation: 6,
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: darkCardClr,
      modalBackgroundColor: darkCardClr,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),

    // Enhanced divider and other elements
    dividerColor: Colors.white24,
    dividerTheme: const DividerThemeData(
      color: Colors.white24,
      thickness: 1,
      space: 1,
    ),
  );

  TextStyle get headingStyle {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.white : Colors.black,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  TextStyle get subHeadingStyle {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.white : Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  TextStyle get titleStyle {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.white : Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  TextStyle get subTitleStyle {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.white : Colors.black,
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  TextStyle get bodyStyle {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.white : Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  TextStyle get body2Style {
    return GoogleFonts.lato(
      textStyle: TextStyle(
        color: Get.isDarkMode ? Colors.grey[200] : Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
