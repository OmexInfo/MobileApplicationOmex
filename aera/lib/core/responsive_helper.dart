
import 'package:flutter/cupertino.dart';

class ResponsiveHelper {
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600;
  }

  static double getHorizontalPadding(BuildContext context) {
    return isTablet(context) ? 40.0 : 28.0;
  }

  static double getFontSize(BuildContext context, double mobile, double tablet) {
    return isTablet(context) ? tablet : mobile;
  }

  static double getDrawerWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return isTablet(context) ? width * 0.5 : width * 0.8;
  }
}