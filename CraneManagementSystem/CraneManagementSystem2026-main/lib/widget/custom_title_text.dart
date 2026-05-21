import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/widget/custom_divider.dart';
import 'package:flutter/material.dart';

class CustomTitleText extends StatelessWidget {
  final String text;
  final Color? txtColor;
  final double? thickness;

  const CustomTitleText(
      {super.key, required this.text, this.txtColor, this.thickness});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
         const CustomDivider(
          thickness: 0.5,
        ),
        Center(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 18,
              color: txtColor ?? ColorConfig.lightPrimaryColor,
            ),
          ),
        ),
        const CustomDivider(
          thickness:  0.5,
        ),
      ],
    );
  }
}
