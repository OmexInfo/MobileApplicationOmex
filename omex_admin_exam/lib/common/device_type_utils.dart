import 'package:flutter/material.dart';

enum DeviceType { desktop, largeTablet, tablet, mobile, smallMobile }
enum FontSize { small, medium, large, title, heading, display }
enum SpacingSize { small, medium, large, extraLarge }
enum DeviceOrientation { portrait, landscape }

class DeviceUtils {
  // Private constructor to prevent instantiation
  DeviceUtils._();

  // Breakpoints
  static const double smallMobileMaxWidth = 360;
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 900;
  static const double largeTabletMaxWidth = 1200;

  /// Get device type based on screen width
  static DeviceType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width <= smallMobileMaxWidth) {
      return DeviceType.smallMobile;
    } else if (width <= mobileMaxWidth) {
      return DeviceType.mobile;
    } else if (width <= tabletMaxWidth) {
      return DeviceType.tablet;
    } else if (width <= largeTabletMaxWidth) {
      return DeviceType.largeTablet;
    } else {
      return DeviceType.desktop;
    }
  }

  /// Check if device is small mobile
  static bool isSmallMobile(BuildContext context) {
    return getDeviceType(context) == DeviceType.smallMobile;
  }

  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    return getDeviceType(context) == DeviceType.mobile;
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    return getDeviceType(context) == DeviceType.tablet;
  }

  /// Check if device is large tablet
  static bool isLargeTablet(BuildContext context) {
    return getDeviceType(context) == DeviceType.largeTablet;
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return getDeviceType(context) == DeviceType.desktop;
  }

  /// Get screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  /// Get screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  /// Get device orientation
  static DeviceOrientation getOrientation(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return size.width > size.height
        ? DeviceOrientation.landscape
        : DeviceOrientation.portrait;
  }

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return getOrientation(context) == DeviceOrientation.landscape;
  }

  /// Check if device is in portrait mode
  static bool isPortrait(BuildContext context) {
    return getOrientation(context) == DeviceOrientation.portrait;
  }

  /// Get responsive padding based on device type
  static EdgeInsets getResponsivePadding(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);
    double padding;

    switch (deviceType) {
      case DeviceType.smallMobile:
        padding = smallMobile ?? 12.0;
        break;
      case DeviceType.mobile:
        padding = mobile ?? 16.0;
        break;
      case DeviceType.tablet:
        padding = tablet ?? 24.0;
        break;
      case DeviceType.largeTablet:
        padding = largeTablet ?? 28.0;
        break;
      case DeviceType.desktop:
        padding = desktop ?? 32.0;
        break;
    }

    return EdgeInsets.all(padding);
  }

  static double getCardMaxWidth(double width) {
    if (width <= smallMobileMaxWidth) return double.infinity; // Small Mobile
    if (width <= mobileMaxWidth) return double.infinity; // Mobile
    if (width <= tabletMaxWidth) return 500.0; // Tablet
    if (width <= largeTabletMaxWidth) return 450.0; // Large Tablet
    return 400.0; // Desktop
  }

  /// Get responsive horizontal padding
  static double getHorizontalPadding(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 12.0;
      case DeviceType.mobile:
        return mobile ?? 16.0;
      case DeviceType.tablet:
        return tablet ?? 32.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 40.0;
      case DeviceType.desktop:
        return desktop ?? 48.0;
    }
  }

  /// Get responsive vertical padding
  static double getVerticalPadding(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 12.0;
      case DeviceType.mobile:
        return mobile ?? 16.0;
      case DeviceType.tablet:
        return tablet ?? 24.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 28.0;
      case DeviceType.desktop:
        return desktop ?? 32.0;
    }
  }

  /// Get responsive font size
  static double getFontSize(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 12.0;
      case DeviceType.mobile:
        return mobile ?? 14.0;
      case DeviceType.tablet:
        return tablet ?? 16.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 17.0;
      case DeviceType.desktop:
        return desktop ?? 18.0;
    }
  }

  /// Get responsive title font size
  static double getTitleFontSize(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 20.0;
      case DeviceType.mobile:
        return mobile ?? 24.0;
      case DeviceType.tablet:
        return tablet ?? 28.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 30.0;
      case DeviceType.desktop:
        return desktop ?? 32.0;
    }
  }

  /// Get responsive subtitle font size
  static double getSubtitleFontSize(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 12.0;
      case DeviceType.mobile:
        return mobile ?? 14.0;
      case DeviceType.tablet:
        return tablet ?? 16.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 17.0;
      case DeviceType.desktop:
        return desktop ?? 18.0;
    }
  }

  /// Get responsive icon size
  static double getIconSize(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 20.0;
      case DeviceType.mobile:
        return mobile ?? 24.0;
      case DeviceType.tablet:
        return tablet ?? 28.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 30.0;
      case DeviceType.desktop:
        return desktop ?? 32.0;
    }
  }

  /// Get responsive button height
  static double getButtonHeight(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 44.0;
      case DeviceType.mobile:
        return mobile ?? 48.0;
      case DeviceType.tablet:
        return tablet ?? 52.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 54.0;
      case DeviceType.desktop:
        return desktop ?? 56.0;
    }
  }

  /// Get responsive border radius
  static double getBorderRadius(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 6.0;
      case DeviceType.mobile:
        return mobile ?? 8.0;
      case DeviceType.tablet:
        return tablet ?? 12.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 14.0;
      case DeviceType.desktop:
        return desktop ?? 16.0;
    }
  }

  /// Get responsive card elevation
  static double getCardElevation(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 1.0;
      case DeviceType.mobile:
        return mobile ?? 2.0;
      case DeviceType.tablet:
        return tablet ?? 4.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 5.0;
      case DeviceType.desktop:
        return desktop ?? 6.0;
    }
  }

  /// Get responsive container max width
  static double getContainerMaxWidth(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? double.infinity;
      case DeviceType.mobile:
        return mobile ?? double.infinity;
      case DeviceType.tablet:
        return tablet ?? 600.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 800.0;
      case DeviceType.desktop:
        return desktop ?? 1200.0;
    }
  }

  /// Get responsive grid column count
  static int getGridColumnCount(BuildContext context, {
    int? smallMobile,
    int? mobile,
    int? tablet,
    int? largeTablet,
    int? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 1;
      case DeviceType.mobile:
        return mobile ?? 1;
      case DeviceType.tablet:
        return tablet ?? 2;
      case DeviceType.largeTablet:
        return largeTablet ?? 3;
      case DeviceType.desktop:
        return desktop ?? 4;
    }
  }

  /// Get responsive spacing
  static double getSpacing(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return smallMobile ?? 6.0;
      case DeviceType.mobile:
        return mobile ?? 8.0;
      case DeviceType.tablet:
        return tablet ?? 12.0;
      case DeviceType.largeTablet:
        return largeTablet ?? 14.0;
      case DeviceType.desktop:
        return desktop ?? 16.0;
    }
  }

  /// Get responsive card padding
  static EdgeInsets getCardPadding(BuildContext context, {
    double? smallMobile,
    double? mobile,
    double? tablet,
    double? largeTablet,
    double? desktop,
  }) {
    final deviceType = getDeviceType(context);
    double padding;

    switch (deviceType) {
      case DeviceType.smallMobile:
        padding = smallMobile ?? 12.0;
        break;
      case DeviceType.mobile:
        padding = mobile ?? 16.0;
        break;
      case DeviceType.tablet:
        padding = tablet ?? 24.0;
        break;
      case DeviceType.largeTablet:
        padding = largeTablet ?? 28.0;
        break;
      case DeviceType.desktop:
        padding = desktop ?? 32.0;
        break;
    }

    return EdgeInsets.all(padding);
  }

  /// Get font size based on FontSize enum
  static double getFontSizeByType(BuildContext context, FontSize fontSize) {
    final deviceType = getDeviceType(context);

    switch (fontSize) {
      case FontSize.small:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 10.0;
          case DeviceType.mobile:
            return 12.0;
          case DeviceType.tablet:
            return 13.0;
          case DeviceType.largeTablet:
            return 14.0;
          case DeviceType.desktop:
            return 14.0;
        }
      case FontSize.medium:
        return getFontSize(context);
      case FontSize.large:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 16.0;
          case DeviceType.mobile:
            return 18.0;
          case DeviceType.tablet:
            return 20.0;
          case DeviceType.largeTablet:
            return 21.0;
          case DeviceType.desktop:
            return 22.0;
        }
      case FontSize.title:
        return getTitleFontSize(context);
      case FontSize.heading:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 28.0;
          case DeviceType.mobile:
            return 32.0;
          case DeviceType.tablet:
            return 36.0;
          case DeviceType.largeTablet:
            return 38.0;
          case DeviceType.desktop:
            return 40.0;
        }
      case FontSize.display:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 36.0;
          case DeviceType.mobile:
            return 42.0;
          case DeviceType.tablet:
            return 48.0;
          case DeviceType.largeTablet:
            return 52.0;
          case DeviceType.desktop:
            return 56.0;
        }
    }
  }

  /// Get spacing based on SpacingSize enum
  static double getSpacingBySize(BuildContext context, SpacingSize spacingSize) {
    final deviceType = getDeviceType(context);

    switch (spacingSize) {
      case SpacingSize.small:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 4.0;
          case DeviceType.mobile:
            return 6.0;
          case DeviceType.tablet:
            return 8.0;
          case DeviceType.largeTablet:
            return 9.0;
          case DeviceType.desktop:
            return 10.0;
        }
      case SpacingSize.medium:
        return getSpacing(context);
      case SpacingSize.large:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 16.0;
          case DeviceType.mobile:
            return 20.0;
          case DeviceType.tablet:
            return 24.0;
          case DeviceType.largeTablet:
            return 26.0;
          case DeviceType.desktop:
            return 28.0;
        }
      case SpacingSize.extraLarge:
        switch (deviceType) {
          case DeviceType.smallMobile:
            return 24.0;
          case DeviceType.mobile:
            return 32.0;
          case DeviceType.tablet:
            return 40.0;
          case DeviceType.largeTablet:
            return 44.0;
          case DeviceType.desktop:
            return 48.0;
        }
    }
  }

  /// Get device pixel ratio
  static double getPixelRatio(BuildContext context) {
    return MediaQuery.of(context).devicePixelRatio;
  }

  /// Get text scale factor
  static double getTextScaleFactor(BuildContext context) {
    return MediaQuery.of(context).textScaleFactor;
  }

  /// Get status bar height
  static double getStatusBarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  /// Get bottom padding (for devices with home indicator)
  static double getBottomPadding(BuildContext context) {
    return MediaQuery.of(context).padding.bottom;
  }

  /// Get keyboard height
  static double getKeyboardHeight(BuildContext context) {
    return MediaQuery.of(context).viewInsets.bottom;
  }

  /// Check if keyboard is visible
  static bool isKeyboardVisible(BuildContext context) {
    return getKeyboardHeight(context) > 0;
  }

  /// Get safe area padding
  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  /// Get device info as a formatted string (useful for debugging)
  static String getDeviceInfo(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final deviceType = getDeviceType(context);
    final orientation = getOrientation(context);
    final pixelRatio = getPixelRatio(context);
    final textScale = getTextScaleFactor(context);

    return '''
Device Type: ${deviceType.name}
Screen Size: ${size.width.toStringAsFixed(1)} x ${size.height.toStringAsFixed(1)}
Orientation: ${orientation.name}
Pixel Ratio: ${pixelRatio.toStringAsFixed(2)}
Text Scale: ${textScale.toStringAsFixed(2)}
Status Bar Height: ${getStatusBarHeight(context).toStringAsFixed(1)}
Bottom Padding: ${getBottomPadding(context).toStringAsFixed(1)}
Keyboard Visible: ${isKeyboardVisible(context)}
''';
  }

  /// Get responsive app bar height
  static double getAppBarHeight(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return 48.0;
      case DeviceType.mobile:
        return 56.0;
      case DeviceType.tablet:
        return 64.0;
      case DeviceType.largeTablet:
        return 68.0;
      case DeviceType.desktop:
        return 72.0;
    }
  }

  /// Get responsive bottom navigation bar height
  static double getBottomNavHeight(BuildContext context) {
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return 56.0;
      case DeviceType.mobile:
        return 60.0;
      case DeviceType.tablet:
        return 64.0;
      case DeviceType.largeTablet:
        return 68.0;
      case DeviceType.desktop:
        return 72.0;
    }
  }

  /// Check if device supports hover interactions
  static bool supportsHover(BuildContext context) {
    return isDesktop(context) || isLargeTablet(context);
  }

  /// Get responsive dialog width
  static double getDialogWidth(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    final deviceType = getDeviceType(context);

    switch (deviceType) {
      case DeviceType.smallMobile:
        return screenWidth * 0.9;
      case DeviceType.mobile:
        return screenWidth * 0.85;
      case DeviceType.tablet:
        return 400.0;
      case DeviceType.largeTablet:
        return 500.0;
      case DeviceType.desktop:
        return 600.0;
    }
  }
}