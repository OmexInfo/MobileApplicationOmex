import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/painter.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';

import '../utils/app_utils.dart';

class DashboardMultipleCardList extends StatelessWidget {
  final String count;
  final String text;
  final int percentage;

  const DashboardMultipleCardList({
    Key? key,
    required this.count,
    required this.text,
    required this.percentage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      width: MediaQuery.of(context).size.width - 35,
      //margin: const EdgeInsets.only(right: 10),
      //padding: const EdgeInsets.symmetric(horizontal: 10),

      margin: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
              height: 70,
              width: 70,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ColorConfig.lightPrimaryColor,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: getColorWithOpacity(Colors.grey, 0.5), spreadRadius: 0, blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Center(
                child: Text(count,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
              )),
          Expanded(
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                ),
              ),
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 50,
                width: 50,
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
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black),
              ),
            ],
          ),
          //const SizedBox(
          //  width: 20,
          //)
        ],
      ),
    );
  }
}
