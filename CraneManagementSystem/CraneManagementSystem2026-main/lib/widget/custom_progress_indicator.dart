import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';
import 'package:fleet_management/component/painter.dart';

import '../utils/app_utils.dart'; // Make sure to import your custom painter

class ContainerWithCircularProgressBar extends StatelessWidget {
  final String name;
  final int percentage;

  const ContainerWithCircularProgressBar({
    Key? key,
    required this.name,
    required this.percentage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      //margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: getColorWithOpacity(Colors.grey, 0.5),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 82,
                width: 82,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: percentage / 100),
                  duration: const Duration(milliseconds: 500),
                  // Adjust the duration as needed
                  builder: (context, value, child) {
                    return CustomPaint(
                      painter: CircularProgressPainter(
                        percentage: (value * 100).toInt(),
                        backgroundColor: const Color(0xFF4E5772),
                        gradientColors: [
                          const Color(0xFFFBB040),
                          const Color(0xFFF69F1D),
                          const Color(0xFFED5000),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Text(
                '$percentage%',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              textAlign: TextAlign.center,
              name,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
