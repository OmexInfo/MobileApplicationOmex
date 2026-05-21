import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';

class CustomProgressDialog extends StatefulWidget {
  final String message;

  const CustomProgressDialog({super.key, this.message = 'Please Wait...'});

  @override
  _CustomProgressDialogState createState() => _CustomProgressDialogState();
}

class _CustomProgressDialogState extends State<CustomProgressDialog> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Colors.transparent.withOpacity(0.1),
          ),
          Center(
            child: Container(
              width: 250,
              height: 130,
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 8.0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AnimatedBuilder(
                    animation: _opacityAnimation,
                    builder: (context, child) {
                      return Opacity(opacity: _opacityAnimation.value, child: child);
                    },
                    child: Image.asset("assets/images/logo.webp", fit: BoxFit.contain).marginAll(1),
                  ),
/*
                  Text("Please wait while load data", style: TextStyle(color: ColorConfig.darkGray, fontWeight: FontWeight.w500, fontSize: 16))
                      .marginAll(1),
*/
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
