import 'package:flutter/material.dart';
import '../component/color_config.dart';

class CustomDivider extends StatelessWidget {
  final Color? color;
  final double? thickness;

  const CustomDivider({super.key, this.color, this.thickness});

  @override
  Widget build(BuildContext context) {
    return Divider(
      thickness: thickness ?? 0.5,
      color: color ?? ColorConfig.gray,
    );
  }
}
