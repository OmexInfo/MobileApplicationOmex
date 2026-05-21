import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:flutter/material.dart';

import '../../utils/color_config.dart';

class CustomButtonWithoutLoading extends StatefulWidget {
  final String buttonText;
  final double? width;
  final VoidCallback onPressed;

  const CustomButtonWithoutLoading({super.key, required this.buttonText, this.width, required this.onPressed});

  @override
  State<CustomButtonWithoutLoading> createState() => _CustomButtonWithoutLoadingState();
}

class _CustomButtonWithoutLoadingState extends State<CustomButtonWithoutLoading> {
  bool _isButtonEnabled = true;

  @override
  Widget build(BuildContext context) {
    Color buttonColor = _isButtonEnabled ? ColorConfig.lightPrimaryColor : ColorConfig.lightPrimaryColor.withCustomOpacity(0.5);
    return SizedBox(
      height: 30,
      width: widget.width ?? double.infinity,
      child: ElevatedButton(
        onPressed: _isButtonEnabled ? () => _handleOnPressed() : null,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(buttonColor),
          shape: WidgetStateProperty.all<OutlinedBorder>(RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0))),
        ),
        child: Text(
          widget.buttonText,
          style: TextStyle(fontSize: 14, color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white, fontWeight: FontWeight.normal),
        ),
      ),
    );
  }

  void _handleOnPressed() {
    if (!mounted) return;
    setState(() {
      _isButtonEnabled = false;
    });
    widget.onPressed.call();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isButtonEnabled = true;
        });
      }
    });
  }
}
