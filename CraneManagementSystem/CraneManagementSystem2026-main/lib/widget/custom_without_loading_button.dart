/*import 'package:fleet_management/component/color_config.dart';
import 'package:flutter/material.dart';

class CustomButtonWithoutLoading extends StatelessWidget {
  final String buttonText;
  final VoidCallback onPressed;

  const CustomButtonWithoutLoading({
    super.key,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    Color textColor =
        theme.brightness == Brightness.light ? Colors.white : Colors.black;

    return SizedBox(
      height: 30,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
          shape: MaterialStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(8.0), // Adjust the radius as needed
            ),
          ),
          //padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
          //  const EdgeInsets.all(16.0), // Adjust the padding as needed
          //),
        ),
        child: Text(
          buttonText,
          style: TextStyle(color: textColor,fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}*/

import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';

import '../utils/app_utils.dart';

class CustomButtonWithoutLoading extends StatefulWidget {
  final String buttonText;
  final VoidCallback onPressed;

  const CustomButtonWithoutLoading({
    Key? key,
    required this.buttonText,
    required this.onPressed,
  }) : super(key: key);

  //@override
  //_CustomButtonWithoutLoadingState createState() =>
  //    _CustomButtonWithoutLoadingState();

  @override
  State<CustomButtonWithoutLoading> createState() => _CustomButtonWithoutLoadingState();
}

class _CustomButtonWithoutLoadingState extends State<CustomButtonWithoutLoading> {
  bool _isButtonEnabled = true;

  @override
  Widget build(BuildContext context) {
    Color buttonColor = _isButtonEnabled ? ColorConfig.lightPrimaryColor : getColorWithOpacity(ColorConfig.lightPrimaryColor, 0.5);
    return SizedBox(
      height: 30,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isButtonEnabled ? () => _handleOnPressed() : null,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(buttonColor),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
        child: Text(
          widget.buttonText,
          style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _handleOnPressed() {
    if (!mounted) return; // Check if the widget is still mounted

    setState(() {
      _isButtonEnabled = false;
    });

    // Call the provided onPressed callback
    widget.onPressed.call();

    // After 3 seconds, enable the button again
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // Check if the widget is still mounted before calling setState
        setState(() {
          _isButtonEnabled = true;
        });
      }
    });
  }
}
