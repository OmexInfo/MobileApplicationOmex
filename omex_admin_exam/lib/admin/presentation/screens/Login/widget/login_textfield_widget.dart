import 'package:flutter/material.dart';
import '../../../../../core/constants/color.dart';

class LoginTextFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final bool isMobile;

  const LoginTextFieldWidget({
    super.key,
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    required this.isMobile,
  });

  @override
  State<LoginTextFieldWidget> createState() => _LoginTextFieldWidgetState();
}

class _LoginTextFieldWidgetState extends State<LoginTextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: widget.obscureText,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: Icon(widget.prefixIcon, color: appBarColor),
        suffixIcon: widget.suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.isMobile ? 10 : 12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.isMobile ? 10 : 12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.isMobile ? 10 : 12),
          borderSide: BorderSide(color: appBarColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          horizontal: widget.isMobile ? 14 : 16,
          vertical: widget.isMobile ? 14 : 16,
        ),
        labelStyle: TextStyle(
          fontSize: widget.isMobile ? 14 : 16,
          color: Colors.grey[700],
        ),
        hintStyle: TextStyle(
          fontSize: widget.isMobile ? 14 : 16,
          color: Colors.grey[500],
        ),
      ),
      style: TextStyle(fontSize: widget.isMobile ? 14 : 16),
    );
  }
}
