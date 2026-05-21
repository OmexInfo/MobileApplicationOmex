import 'package:fleet_management/widget/custom_divider.dart';
import 'package:flutter/material.dart';

class CustomTitleText2 extends StatelessWidget {
  final String text;
  final bool visible;
  final Color? txtColor;
  final double? thickness;

  const CustomTitleText2(
      {super.key,
      required this.visible,
      required this.text,
      this.txtColor,
      this.thickness});

  @override
  Widget build(BuildContext context) {
    return Visibility(
        visible: visible,
        child: Column(
          children: [
            CustomDivider(
              thickness: 1,
              color: Theme.of(context).primaryColor,
            ),
            Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: txtColor ?? Theme.of(context).primaryColor,
                ),
              ),
            ),
            CustomDivider(
              thickness: 1,
              color: Theme.of(context).primaryColor,
            ),
          ],
        ));
  }
}
