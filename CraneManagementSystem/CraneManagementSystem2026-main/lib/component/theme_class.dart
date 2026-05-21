import 'package:fleet_management/component/color_config.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeClass {
  static const String _fontFamily = 'Poppins';

  static TextTheme _appTextTheme(Brightness brightness) {
    final base = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    final googleTheme = GoogleFonts.poppinsTextTheme(base);
    final textColor = brightness == Brightness.dark ? Colors.white : Colors.black;

    return googleTheme.copyWith(
      displayLarge: googleTheme.displayLarge?.copyWith(color: textColor),
      displayMedium: googleTheme.displayMedium?.copyWith(color: textColor),
      displaySmall: googleTheme.displaySmall?.copyWith(color: textColor),
      headlineLarge: googleTheme.headlineLarge?.copyWith(color: textColor),
      headlineMedium: googleTheme.headlineMedium?.copyWith(color: textColor),
      headlineSmall: googleTheme.headlineSmall?.copyWith(color: textColor),
      titleLarge: googleTheme.titleLarge?.copyWith(color: textColor),
      titleMedium: googleTheme.titleMedium?.copyWith(color: textColor),
      titleSmall: googleTheme.titleSmall?.copyWith(color: textColor),
      bodyLarge: googleTheme.bodyLarge?.copyWith(color: textColor),
      bodyMedium: googleTheme.bodyMedium?.copyWith(color: textColor),
      bodySmall: googleTheme.bodySmall?.copyWith(
        color: textColor,
        fontWeight: FontWeight.normal,
        fontSize: 16,
      ),
      labelLarge: googleTheme.labelLarge?.copyWith(color: textColor),
      labelMedium: googleTheme.labelMedium?.copyWith(color: textColor),
      labelSmall: googleTheme.labelSmall?.copyWith(color: textColor),
    );
  }

  static final TextStyle _appBarTitleStyle = GoogleFonts.poppins(
    color: Colors.white,
    fontWeight: FontWeight.w500,
    fontSize: 20,
  );

  static ThemeData lightTheme = ThemeData(
    fontFamily: _fontFamily,
    primaryColor: ColorConfig.lightPrimaryColor,
    colorScheme: const ColorScheme.light(primary: ColorConfig.lightPrimaryColor),
    scaffoldBackgroundColor: Colors.white,
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.lightPrimaryColor,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.black,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: _appBarTitleStyle,
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: GoogleFonts.poppins(color: Colors.black),
      disabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.black),
      ),
    ),
    textTheme: _appTextTheme(Brightness.light),
    primaryTextTheme: _appTextTheme(Brightness.light),
    cardColor: Colors.white,
    floatingActionButtonTheme:
        const FloatingActionButtonThemeData(foregroundColor: Colors.white),
  );

  static ThemeData darkTheme = ThemeData(
    fontFamily: _fontFamily,
    primaryColor: ColorConfig.lightPrimaryColor,
    colorScheme: const ColorScheme.dark(primary: ColorConfig.lightPrimaryColor),
    scaffoldBackgroundColor: Colors.grey,
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.lightPrimaryColor,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      titleTextStyle: _appBarTitleStyle,
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: GoogleFonts.poppins(color: Colors.white),
      disabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
    ),
    textTheme: _appTextTheme(Brightness.dark),
    primaryTextTheme: _appTextTheme(Brightness.dark),
    cardColor: Colors.black,
    floatingActionButtonTheme:
        const FloatingActionButtonThemeData(foregroundColor: Colors.white),
  );
}
