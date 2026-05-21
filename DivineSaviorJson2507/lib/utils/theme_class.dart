import 'package:divine_savior_2507/utils/color_config.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeClass {
  static ThemeData lightTheme = ThemeData(
    primaryColor: ColorConfig.lightPrimaryColor,
    colorScheme: const ColorScheme.light(primary: ColorConfig.lightPrimaryColor),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 20),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: Colors.black),
      disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: ColorConfig.lightPrimaryColor,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData.light().textTheme.copyWith(
        bodySmall: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.normal,
          fontSize: 16,
        ),
      ),
    ),
    cardColor: Colors.white,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(foregroundColor: Colors.white),
  );

  static ThemeData darkTheme = ThemeData(
    primaryColor: ColorConfig.lightPrimaryColor,
    colorScheme: const ColorScheme.dark(primary: ColorConfig.lightPrimaryColor),
    scaffoldBackgroundColor: Colors.grey,
    appBarTheme: const AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 20),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: Colors.white),
      disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
    ),
    textTheme: ThemeData.dark().textTheme.copyWith(
      bodySmall: const TextStyle(color: Colors.white, fontWeight: FontWeight.normal, fontSize: 16),
    ),
    cardColor: Colors.black,
    floatingActionButtonTheme: const FloatingActionButtonThemeData(foregroundColor: Colors.white),
  );
}
