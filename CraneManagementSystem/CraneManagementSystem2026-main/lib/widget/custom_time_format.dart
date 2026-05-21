import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomTimePicker {
  static String currentTime24() {
    if (PreferenceUtils.getIs24HourFormat().toString().toLowerCase() == 'true') {
      DateFormat timeFormat = DateFormat('HH:mm');
      String currentTime = timeFormat.format(DateTime.now());
      return currentTime;
    } else {
      DateFormat timeFormat = DateFormat('hh:mm a');
      String currentTime = timeFormat.format(DateTime.now());
      return currentTime;
    }

    //String currentTime1 = DateFormat.jm().format(DateTime.now());
  }

  static String formatTime2(TimeOfDay timeOfDay) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);
    DateFormat timeFormat = DateFormat('hh:mm a');
    String selected = timeFormat.format(dateTime);
    return selected;
  }

  static String formatTime24(TimeOfDay timeOfDay) {
    return '${timeOfDay.hour.toString().padLeft(2, '0')}:${timeOfDay.minute.toString().padLeft(2, '0')}';
  }

  static void allTimeEnable24(BuildContext context, TextEditingController controller) async {
    if (PreferenceUtils.getIs24HourFormat().toString().toLowerCase() == 'true') {
      final TimeOfDay? timeOfDay = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (BuildContext context, Widget? child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          );
        },
      );

      if (timeOfDay != null) {
        controller.text = formatTime24(timeOfDay);
      }
    } else {
      final TimeOfDay? timeOfDay = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (BuildContext context, Widget? child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        },
      );

      if (timeOfDay != null) {
        controller.text = formatTime2(timeOfDay);
      }
    }
  }
}
