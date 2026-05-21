import 'package:flutter/material.dart';

class CustomMsgShow extends StatelessWidget {
  final String imagePath;
  final String buttonText;
  final String msgText;
  final String additionalText;
  final VoidCallback onPressed;

  const CustomMsgShow({
    super.key,
    required this.imagePath,
    required this.buttonText,
    required this.msgText,
    required this.additionalText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20.0),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(imagePath, width: 250, height: 250, fit: BoxFit.contain),
          const SizedBox(height: 50),
          Text(msgText, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 10), // Adjust the spacing between the texts
          Text(additionalText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal), textAlign: TextAlign.center)
        ],
      ),
    );
  }
}
