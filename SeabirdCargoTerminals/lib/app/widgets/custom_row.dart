import 'package:flutter/material.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';

class CustomRow extends StatelessWidget {
  final String title;
  final String value;

  const CustomRow({
    Key? key,
    required this.title,
    required this.value,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(flex: 2, child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: ColorConfig.black))),
          Flexible(flex: 3, child: Text(value, style: TextStyle(color: ColorConfig.black))),
        ],
      ),
    );
  }
}
