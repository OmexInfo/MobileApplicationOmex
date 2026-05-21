import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ===================== COLORS ======================
  // Primary Blue Palette
  static const Color primaryBlue = Color(0xFF0063a5);
  static const Color primaryBlueLight = Color(0xFF0063a5);
  static const Color primaryBlueDark = Color(0xFF002171);
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color skyBlue = Color(0xFF64B5F6);

  // Dark Theme Colors
  static const Color backgroundDark = Color(0xFF050505);
  static const Color surfaceDark = Color(0xFF0A0E1A);
  static const Color surfaceVariantDark = Color(0xFF1A1F2E);
  static const Color cardDark = Color(0xFF0E1621);
  static const Color orderCardDark = Color(0x1A0063a5);

  static const Color textPrimary = Color(0xFFE3F2FD);
  static const Color textSecondary = Color(0xFFB3C7E6);
  static const Color textTertiary = Color(0xFF8FA9CC);
  static const Color textWhite = Color(0xFFFAFAFA);

  static const Color successBlue = Color(0xFF42A5F5);
  static const Color warningAmber = Color(0xFFFFB74D);
  static const Color errorRed = Color(0xFFEF5350);

  static const Color dividerColor = Color(0xFF2C3546);
  static const Color shadowColor = Color(0x40000000);

  // Light Theme Colors
  static const Color primaryLight = Color(0xFF0063a5);
  static const Color primaryDarkLight = Color(0xFF002171);
  static const Color secondaryLight = Color(0xFF42A5F5);
  static const Color surfaceLight = Color(0xFFFAFAFA);
  static const Color surfaceVariantLight = Color(0xFFF5F7FA);
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color onSurfaceLight = Color(0xFF1C1C1E);
  static const Color onSurfaceVariantLight = Color(0xFF48484A);
  static const Color successLight = Color(0xFF42A5F5);
  static const Color warningLight = Color(0xFFFF9500);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color cardLight = Color(0xFFF5F7FA);
  static const Color outlineLight = Color(0xFFE1E8F0);

  /// Primary filled / elevated / outlined / text buttons.
  static const Color primaryButton = Color(0xFFe9292f);

  /// Primary CTA / accent color (same as [primaryButton]; icons, links, checks).
  static const Color primaryAction = primaryDarkLight;

  /// SnackBar positive feedback (distinct from [successLight] which is blue).
  static const Color snackSuccessGreen = Color(0xFF2E7D32);

  // ==================================================
  //                 DARK THEME
  // ==================================================
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundDark,
    cardColor: cardDark,
    colorScheme: ColorScheme.dark(
      primary: primaryButton,
      onPrimary: textWhite,
      secondary: accentBlue,
      surface: surfaceDark,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      error: errorRed,
      primaryContainer: primaryBlueDark,
      secondaryContainer: skyBlue,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceDark,
      foregroundColor: primaryBlue,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: primaryBlue,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
    ),
    textTheme: _textTheme(false),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      contentTextStyle: GoogleFonts.poppins(color: textWhite, fontSize: 14, fontWeight: FontWeight.w500),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryButton,
        foregroundColor: textWhite,
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        textStyle: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryButton,
        foregroundColor: textWhite,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryButton,
        side: BorderSide(color: primaryButton, width: 1),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primaryButton),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceVariantDark,
      labelStyle: GoogleFonts.poppins(color: textSecondary),
      hintStyle: GoogleFonts.poppins(color: textTertiary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: dividerColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: dividerColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: primaryBlue, width: 1),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primaryBlue,
      unselectedLabelColor: textSecondary,
      indicatorColor: primaryBlue,
      labelStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
    dividerColor: dividerColor,
  );

  // ==================================================
  //                 LIGHT THEME
  // ==================================================
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: backgroundLight,
    cardColor: cardLight,
    colorScheme: ColorScheme.light(
      primary: primaryButton,
      onPrimary: Colors.white,
      secondary: secondaryLight,
      surface: surfaceLight,
      onSurface: onSurfaceLight,
      error: errorLight,
      primaryContainer: primaryBlueLight,
      secondaryContainer: skyBlue,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceLight,
      foregroundColor: primaryLight,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: primaryLight,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
    ),
    textTheme: _textTheme(true),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      contentTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryButton,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        textStyle: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryButton,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryButton,
        side: BorderSide(color: primaryButton, width: 1),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: primaryButton),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceVariantLight,
      labelStyle: GoogleFonts.poppins(color: onSurfaceVariantLight),
      hintStyle: GoogleFonts.poppins(color: onSurfaceVariantLight.withValues(alpha: 0.6)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: outlineLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: outlineLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: primaryLight, width: 1),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primaryLight,
      unselectedLabelColor: onSurfaceVariantLight,
      indicatorColor: primaryLight,
      labelStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
    dividerColor: outlineLight,
  );

  // ==================================================
  //                 POPPINS TEXT THEME
  // ==================================================
  static TextTheme _textTheme(bool isLight) {
    final Color high = isLight ? onSurfaceLight : textPrimary;
    final Color medium = isLight ? onSurfaceVariantLight : textSecondary;
    final Color low = isLight ? onSurfaceVariantLight.withValues(alpha: 0.6) : textTertiary;

    return TextTheme(
      displayLarge: GoogleFonts.poppins(fontSize: 48, fontWeight: FontWeight.bold, color: high),
      displayMedium: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.bold, color: high),
      displaySmall: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, color: high),
      headlineLarge: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w600, color: high),
      headlineMedium: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: high),
      headlineSmall: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: high),
      titleLarge: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: high),
      titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: high),
      titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: high),
      bodyLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w400, color: high),
      bodyMedium: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: medium),
      bodySmall: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400, color: low),
      labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: high),
      labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: medium),
      labelSmall: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w400, color: low),
    );
  }
}