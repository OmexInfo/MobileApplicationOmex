import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/color_config.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: ColorConfig.lightPrimaryColor,
    scaffoldBackgroundColor: ColorConfig.white,
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      titleTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
      iconTheme: IconThemeData(color: ColorConfig.white),
    ),
    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData.light().textTheme.copyWith(bodyLarge: TextStyle(color: ColorConfig.black), bodyMedium: TextStyle(color: ColorConfig.gray)),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.lightPrimaryColor,
      selectedItemColor: ColorConfig.white,
      unselectedItemColor: ColorConfig.darkGray600,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: ColorConfig.lightPrimaryColor, foregroundColor: ColorConfig.white),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    primaryColor: ColorConfig.darkPrimaryColor,
    scaffoldBackgroundColor: ColorConfig.darkGray,
    appBarTheme: AppBarTheme(
      titleTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
      backgroundColor: ColorConfig.darkPrimaryColor,
      iconTheme: IconThemeData(color: ColorConfig.white),
    ),
    textTheme: GoogleFonts.aBeeZeeTextTheme(
      ThemeData.light().textTheme.copyWith(bodyLarge: TextStyle(color: ColorConfig.white), bodyMedium: TextStyle(color: ColorConfig.gray)),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.darkPrimaryColor,
      selectedItemColor: ColorConfig.white,
      unselectedItemColor: ColorConfig.darkGray600,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: ColorConfig.darkPrimaryColor, foregroundColor: ColorConfig.white),
    ),
  );
}
