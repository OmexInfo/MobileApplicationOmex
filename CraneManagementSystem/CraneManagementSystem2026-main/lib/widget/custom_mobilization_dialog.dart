import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_time_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ConfirmationMobilizationDialog extends StatelessWidget {
  final String title;
  final String remarksPlaceholder;
  final TextEditingController remarksController;
  final TextEditingController dateController;
  final TextEditingController timeController;
  final VoidCallback onYesPressed;
  final VoidCallback onNoPressed;

  const ConfirmationMobilizationDialog({
    Key? key,
    required this.title,
    required this.remarksPlaceholder,
    required this.remarksController,
    required this.dateController,
    required this.timeController,
    required this.onYesPressed,
    required this.onNoPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      content: Column(
        children: <Widget>[
          Row(
            children: [
              Expanded(
                child: DateTextFormField(
                  dateController: dateController,
                  labelText: 'Date',
                  hintText: 'Select date',
                  datePlaceholder: 'Date',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TimeTextFormField(
                  timeController: timeController,
                  labelText: 'Time',
                  hintText: 'Select time',
                  timePlaceholder: 'Time',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CupertinoTextField(
            textInputAction: TextInputAction.next,
            controller: remarksController,
            placeholder: remarksPlaceholder,
            style: TextStyle(
              fontSize: 18,
              color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
            ),
            placeholderStyle: TextStyle(
              fontSize: 18,
              color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
            ),
            maxLines: null,
          ),
        ],
      ),
      actions: <Widget>[
        CupertinoDialogAction(
          onPressed: onNoPressed,
          child: const Text(
            'No',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: onYesPressed,
          child: const Text(
            'Yes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class DateTextFormField extends StatelessWidget {
  final TextEditingController dateController;
  final String labelText;
  final String hintText;
  final String datePlaceholder;

  const DateTextFormField({
    Key? key,
    required this.dateController,
    required this.labelText,
    required this.hintText,
    required this.datePlaceholder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      readOnly: true,
      controller: dateController,
      placeholder: datePlaceholder,
      style: TextStyle(
        color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
      ),
      placeholderStyle: TextStyle(
        color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
      ),
      onTap: () async {
        CustomDatePicker.allDateEnable(context, dateController);
      },
    );
  }
}

class TimeTextFormField extends StatelessWidget {
  final TextEditingController timeController;
  final String labelText;
  final String hintText;
  final String timePlaceholder;

  const TimeTextFormField({
    Key? key,
    required this.timeController,
    required this.labelText,
    required this.hintText,
    required this.timePlaceholder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      readOnly: true,
      controller: timeController,
      placeholder: timePlaceholder,
      style: TextStyle(
        color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
      ),
      placeholderStyle: TextStyle(
        color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
      ),
      onTap: () async {
        CustomTimePicker.allTimeEnable24(context, timeController);
      },
    );
  }
}
