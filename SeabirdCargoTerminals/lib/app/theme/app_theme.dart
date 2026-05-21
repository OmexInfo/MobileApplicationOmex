import 'package:flutter/material.dart';
import '../config/color_config.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: ColorConfig.lightPrimaryColor,
    scaffoldBackgroundColor: ColorConfig.white,
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConfig.lightPrimaryColor,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      iconTheme: IconThemeData(color: ColorConfig.white),
    ),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: ColorConfig.black),
      bodyMedium: TextStyle(color: ColorConfig.gray),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.lightPrimaryColor,
      selectedItemColor: ColorConfig.white,
      unselectedItemColor: ColorConfig.darkGray600,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConfig.lightPrimaryColor,
        foregroundColor: ColorConfig.white,
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    primaryColor: ColorConfig.darkPrimaryColor,
    scaffoldBackgroundColor: ColorConfig.darkGray,
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConfig.darkPrimaryColor,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      iconTheme: IconThemeData(color: ColorConfig.white),
    ),
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: ColorConfig.white),
      bodyMedium: TextStyle(color: ColorConfig.gray),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorConfig.darkPrimaryColor,
      selectedItemColor: ColorConfig.white,
      unselectedItemColor: ColorConfig.darkGray600,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConfig.darkPrimaryColor,
        foregroundColor: ColorConfig.white,
      ),
    ),
  );
}
