import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:suri_agro_fresh/utils/utils.dart';

class CustomAppTheme {
  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: _appBarTheme(),
    textTheme: _textTheme(),
    iconTheme: const IconThemeData(color: Colors.black),
    textButtonTheme: _textButtonTheme(),
    elevatedButtonTheme: _elevatedButtonTheme(),
    outlinedButtonTheme: _outlinedButtonTheme(),
    chipTheme: _chipTheme(),
    inputDecorationTheme: _inputDecorationTheme(),
  );

  static AppBarTheme _appBarTheme() {
    return AppBarTheme(
      backgroundColor: Color(0xFF7CB342),
      elevation: 2,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    );
  }

  static TextTheme _textTheme() {
    final baseColor = Colors.black;

    return TextTheme(
      displayLarge: GoogleFonts.poppins(
        fontSize: 57,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),
      displayMedium: GoogleFonts.poppins(
        fontSize: 45,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),
      displaySmall: GoogleFonts.poppins(
        fontSize: 36,
        fontWeight: FontWeight.bold,
        color: baseColor,
      ),
      headlineLarge: GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: baseColor,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w500, color: baseColor),
      titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: baseColor),
      titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: baseColor),
      bodyLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.normal, color: baseColor),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: baseColor,
      ),
      bodySmall: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.normal, color: baseColor),
      labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: baseColor),
      labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: baseColor),
      labelSmall: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w500, color: baseColor),
    );
  }

  static TextButtonThemeData _textButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.black,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.green,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.black,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14),
        side: BorderSide(color: Colors.black),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ChipThemeData _chipTheme() {
    final baseColor = Colors.black;
    return ChipThemeData(
      backgroundColor: Colors.grey[200]!,
      disabledColor: Colors.grey[400]!,
      selectedColor: Colors.blueAccent,
      secondarySelectedColor: Colors.blueAccent,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      labelStyle: GoogleFonts.poppins(color: baseColor, fontSize: 14),
      secondaryLabelStyle: GoogleFonts.poppins(color: baseColor, fontSize: 14),
      brightness: Brightness.light,
    );
  }

  static InputDecorationTheme _inputDecorationTheme() {
    final baseColor = Colors.black;
    return InputDecorationTheme(
      labelStyle: GoogleFonts.poppins(color: baseColor, fontSize: 14),
      hintStyle: GoogleFonts.poppins(color: getColorWithOpacity(baseColor, 0.6), fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: getColorWithOpacity(baseColor, 0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: baseColor),
      ),
    );
  }
}
