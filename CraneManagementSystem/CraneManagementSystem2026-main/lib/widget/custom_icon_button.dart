import 'package:flutter/material.dart';

class CustomIconButton extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;

  const CustomIconButton({
    Key? key,
    required this.onPressed,
    required this.icon,
  }) : super(key: key);

  //@override
  //_CustomIconButtonState createState() => _CustomIconButtonState();

  @override
  State<CustomIconButton> createState() => _CustomIconButtonState();
}

class _CustomIconButtonState extends State<CustomIconButton> {
  bool _isButtonEnabled = true;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      //color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.grey,
      icon: Icon(widget.icon),
      onPressed: _isButtonEnabled ? () => _handleOnPressed() : null,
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
