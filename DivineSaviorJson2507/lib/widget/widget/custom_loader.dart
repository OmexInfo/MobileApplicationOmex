import 'package:flutter/material.dart';

class CustomLoader extends StatelessWidget {
  const CustomLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset('assets/images/ic_app_logo.gif', width: 40.0, height: 40.0, fit: BoxFit.cover),
    );
  }
}
