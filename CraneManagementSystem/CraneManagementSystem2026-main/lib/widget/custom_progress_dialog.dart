import 'package:flutter/material.dart';

import '../utils/app_utils.dart';

class CustomProgressDialog extends StatelessWidget {
  final String message;

  const CustomProgressDialog({Key? key, this.message = 'Loading...'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(color: getColorWithOpacity(Colors.black, 0.6)),
      Center(
        child: Container(
          width: 128,
          height: 128,
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: getColorWithOpacity(Colors.black, 0.2),
                blurRadius: 8.0,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/images/ic_app_logo.gif",
                width: 64,
                height: 64,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      )
    ]);
  }
}
