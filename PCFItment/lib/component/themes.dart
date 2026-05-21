import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pcfitment/component/color_confing.dart';

class ThemeClass {
  static final String poppinsFamily = GoogleFonts.poppins().fontFamily!;

  static TextTheme _poppinsTextTheme(TextTheme base, Color textColor) {
    return GoogleFonts.poppinsTextTheme(base).apply(
      bodyColor: textColor,
      displayColor: textColor,
    );
  }

  static ThemeData lightTheme = _buildTheme(
    brightness: Brightness.light,
    scaffoldBackground: Colors.white,
    cardColor: Colors.white,
    primaryColor: ColorConfing.lightPrimaryColor,
    textColor: Colors.black,
    secondaryTextColor: Colors.black54,
    drawerBackground: Colors.white,
    tabSelectedColor: Colors.black,
    tabUnselectedColor: Colors.white,
    tabIndicatorColor: Colors.black,
    inputTextColor: Colors.black,
    inputHintColor: Colors.black54,
    dialogContentColor: Colors.black87,
    listSubtitleColor: Colors.black54,
    labelMediumWeight: FontWeight.w900,
  );

  static ThemeData darkTheme = _buildTheme(
    brightness: Brightness.dark,
    scaffoldBackground: Colors.black,
    cardColor: Colors.black,
    primaryColor: ColorConfing.darkPrimaryColor,
    textColor: Colors.white,
    secondaryTextColor: Colors.white70,
    drawerBackground: null,
    tabSelectedColor: Colors.white,
    tabUnselectedColor: Colors.black,
    tabIndicatorColor: Colors.white,
    inputTextColor: Colors.white,
    inputHintColor: Colors.white70,
    dialogContentColor: Colors.white70,
    listSubtitleColor: Colors.white70,
    labelMediumWeight: FontWeight.w500,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color primaryColor,
    required Color textColor,
    required Color secondaryTextColor,
    required Color? drawerBackground,
    required Color tabSelectedColor,
    required Color tabUnselectedColor,
    required Color tabIndicatorColor,
    required Color inputTextColor,
    required Color inputHintColor,
    required Color dialogContentColor,
    required Color listSubtitleColor,
    required FontWeight labelMediumWeight,
  }) {
    final isLight = brightness == Brightness.light;
    final baseTheme = isLight ? ThemeData.light() : ThemeData.dark();

    return ThemeData(
      fontFamily: poppinsFamily,
      brightness: brightness,
      colorScheme: isLight
          ? const ColorScheme.light().copyWith(
              primary: primaryColor,
              secondary: ColorConfing.secondaryColor,
            )
          : const ColorScheme.dark().copyWith(primary: primaryColor),
      scaffoldBackgroundColor: scaffoldBackground,
      cardColor: cardColor,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
          foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
        ),
      ),
      textTheme: _poppinsTextTheme(baseTheme.textTheme, textColor).copyWith(
        labelMedium: GoogleFonts.poppins(
          color: textColor,
          fontWeight: labelMediumWeight,
        ),
        bodyMedium: GoogleFonts.poppins(color: textColor),
        bodySmall: GoogleFonts.poppins(color: textColor),
        bodyLarge: GoogleFonts.poppins(color: textColor),
      ),
      primaryTextTheme: GoogleFonts.poppinsTextTheme(baseTheme.primaryTextTheme),
      drawerTheme: DrawerThemeData(
        backgroundColor: drawerBackground ?? Colors.grey[700],
        elevation: 4,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        toolbarTextStyle: GoogleFonts.poppins(color: Colors.white),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tabSelectedColor,
        unselectedLabelColor: tabUnselectedColor,
        labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(width: 4, color: tabIndicatorColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: GoogleFonts.poppins(color: inputTextColor),
        hintStyle: GoogleFonts.poppins(color: inputHintColor),
        floatingLabelStyle: GoogleFonts.poppins(color: inputTextColor),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: inputTextColor),
        ),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
        contentTextStyle: GoogleFonts.poppins(color: dialogContentColor),
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: GoogleFonts.poppins(color: Colors.white),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: GoogleFonts.poppins(color: textColor),
        subtitleTextStyle: GoogleFonts.poppins(color: listSubtitleColor),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
      ),
    );
  }
}
