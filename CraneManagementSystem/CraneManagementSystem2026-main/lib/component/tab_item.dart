import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TabItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final bool check;

  const TabItem({
    Key? key,
    required this.imagePath,
    required this.title,
    required this.check,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            imagePath,
            width: 15,
            height: 15,
            fit: BoxFit.contain,
            color: check
                ? Colors.white
                : Colors.black, // Use text color of the current theme
          ),
          const SizedBox(width: 5), // Add some space between image and text
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: check
                    ? Colors.white
                    : Colors.black, // Use text color of the current theme
              ),
            ),
          ),
        ],
      ),
    );
  }
}
