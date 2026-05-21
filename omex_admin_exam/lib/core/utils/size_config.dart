import 'package:flutter/widgets.dart';

class SizeConfig {
  static const double btnCorner = 5.0;
  static const double cardCorner = 5.0;
  static const double tabCorner = 50.0;
  static const double tabBackgroundCorner = 50.0;
  static const double floatingBtnCorner = 5.0;
  static const double progressCorner = 5.0;
  static const double ddCorner = 5.0;
  static const double cupertinoDiaHeadFont = 18.0;

  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockWidth;
  static late double blockHeight;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockWidth = screenWidth / 100;
    blockHeight = screenHeight / 100;
  }

  static double getResponsiveWidth(double widthPercent) {
    return blockWidth * widthPercent;
  }

  static double getResponsiveHeight(double heightPercent) {
    return blockHeight * heightPercent;
  }
}
