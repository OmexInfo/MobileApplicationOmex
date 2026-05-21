import 'package:flutter/material.dart';

PreferredSizeWidget customAppBar({
  String? title,
  Widget? leading,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: Colors.green[700],
    elevation: 2,
    centerTitle: true,
    leading: leading,
    actions: actions,
    title: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/splash_logo.png',
          height: 40,
        ),
        const SizedBox(width: 8),
        if (title != null && title.isNotEmpty)
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
      ],
    ),
  );
}
