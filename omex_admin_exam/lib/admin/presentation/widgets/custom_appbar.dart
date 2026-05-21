import 'package:flutter/material.dart';

import '../../../core/constants/color.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String titleText;

  const CustomAppbar({super.key, title, required this.titleText});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      backgroundColor: appBarColor,
      foregroundColor: appBarTextColor,
      title: Text(titleText, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(50);
}
