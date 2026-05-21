import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String buttonText;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isDisable;
  final double btnHeight;

  const CustomButton({
    Key? key,
    required this.buttonText,
    required this.onPressed,
    required this.isLoading,
    this.isDisable = false,
    this.btnHeight = 50,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    //Color buttonColor = isLoading ? Colors.grey : theme.primaryColor;
    //Color textColor =
    //    isLoading ? theme.disabledColor : theme.colorScheme.onPrimary;

    // Apply a blur effect if the button is disabled
    return AbsorbPointer(
      absorbing: isDisable,
      child: Opacity(
        opacity: isDisable ? 0.5 : 1.0,
        child: SizedBox(
          height: btnHeight,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ButtonStyle(
              backgroundColor:
                  WidgetStateProperty.all<Color>(theme.primaryColor),
              shape: WidgetStateProperty.all<OutlinedBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 3,
                    ),
                  )
                : Text(
                    buttonText,
                    style: TextStyle(
                        color: PreferenceUtils.getIsTheme()
                            ? Colors.white
                            : Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }
}
