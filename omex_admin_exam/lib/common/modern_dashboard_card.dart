import 'package:flutter/material.dart';

import 'device_type_utils.dart';

class ModernDashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;
  final bool isWide;
  final DeviceType deviceType;
  final double? maxWidth;

  const ModernDashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
    this.isWide = false,
    required this.deviceType,
    this.maxWidth,
  });

  double getSpacing(SpacingSize size) {
    final multiplier = switch (deviceType) {
      DeviceType.desktop => 1.5,
      DeviceType.largeTablet => 1.3,
      DeviceType.tablet => 1.2,
      DeviceType.mobile => 1.0,
      DeviceType.smallMobile => 0.8,
    };

    return switch (size) {
      SpacingSize.small => 8.0 * multiplier,
      SpacingSize.medium => 16.0 * multiplier,
      SpacingSize.large => 24.0 * multiplier,
      SpacingSize.extraLarge => 32.0 * multiplier,
    };
  }

  double getFontSize(FontSize fontSize) {
    double baseMultiplier = switch (deviceType) {
      DeviceType.desktop => 1.4,
      DeviceType.largeTablet => 1.2,
      DeviceType.tablet => 1.1,
      DeviceType.mobile => 1.0,
      DeviceType.smallMobile => 0.9,
    };

    if (maxWidth != null && maxWidth! < 180) {
      baseMultiplier *= 0.85;
    } else if (maxWidth != null && maxWidth! < 220) {
      baseMultiplier *= 0.9;
    }

    return switch (fontSize) {
      FontSize.small => 13.0 * baseMultiplier,
      FontSize.medium => 18.0 * baseMultiplier,
      FontSize.large => 19.0 * baseMultiplier,
      FontSize.title => 20.0 * baseMultiplier,
      FontSize.heading => 21.0 * baseMultiplier,
      FontSize.display => 22.0 * baseMultiplier,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            minHeight: isWide ? 80 : 120,
            maxWidth: maxWidth ?? double.infinity,
          ),
          padding: EdgeInsets.all(getSpacing(SpacingSize.small)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: isWide ? wideLayout() : compactLayout(),
        ),
      ),
    );
  }

  Widget wideLayout() {
    return Row(
      children: [
        iconContainer(),
        SizedBox(width: getSpacing(SpacingSize.medium)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: getFontSize(FontSize.large),
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(height: getSpacing(SpacingSize.small) / 2),
              Flexible(
                child: Text(
                  subtitle,
                  style: TextStyle(fontSize: getFontSize(FontSize.small), color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.arrow_forward_ios, size: getFontSize(FontSize.medium), color: Colors.grey[400]),
      ],
    );
  }

  Widget compactLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        iconContainer(),
        SizedBox(height: getSpacing(SpacingSize.small)),
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: getFontSize(FontSize.medium),
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(height: getSpacing(SpacingSize.small) / 2),
        Flexible(
          flex: 2,
          child: Text(
            subtitle,
            style: TextStyle(fontSize: getFontSize(FontSize.small), color: Colors.grey[600]),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget iconContainer() {
    return Container(
      padding: EdgeInsets.all(getSpacing(SpacingSize.small)),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: getFontSize(FontSize.title)),
    );
  }
}
