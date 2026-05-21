import 'package:flutter/material.dart';

class ResponsiveHelper {
  final BuildContext context;

  ResponsiveHelper(this.context);

  bool get isTablet => MediaQuery.of(context).size.shortestSide >= 600;

  bool get isLargeTablet => MediaQuery.of(context).size.shortestSide >= 900;

  bool get isWeb => MediaQuery.of(context).size.width > 1200;

  double get screenWidth => MediaQuery.of(context).size.width;

  double get screenHeight => MediaQuery.of(context).size.height;

  double get horizontalPadding {
    if (isWeb) return screenWidth * 0.2;
    if (isLargeTablet) return screenWidth * 0.15;
    if (isTablet) return screenWidth * 0.1;
    return 20.0;
  }

  double get cardMaxWidth {
    if (isWeb) return 1000;
    if (isLargeTablet) return 800;
    if (isTablet) return 600;
    return double.infinity;
  }

  int get crossAxisCount => isLargeTablet ? 2 : 1;
}
