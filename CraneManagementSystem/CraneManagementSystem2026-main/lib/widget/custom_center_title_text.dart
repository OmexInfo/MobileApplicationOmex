import 'package:flutter/material.dart';

class CustomCenterTitleText extends StatelessWidget {
  final String text;
  final bool visible;
  final Color? txtColor;
  final double? thickness;

  const CustomCenterTitleText({super.key, required this.visible, required this.text, this.txtColor, this.thickness});

  @override
  Widget build(BuildContext context) {
    return Visibility(
        visible: visible,
        child: Column(
          children: [
            const SizedBox(
              height: 10,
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
          ],
        ));
  }
}
