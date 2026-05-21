import 'package:flutter/material.dart';

class CustomListRow extends StatelessWidget {
  final String label;
  final String? value;
  final Color? labelColor;
  final Color? valueColor; // New parameter for status color
  final double? labelFontSize; // New parameter for fontsize
  final double? valueFontSize; // New parameter for fontsize

  const CustomListRow({
    Key? key,
    required this.label,
    required this.value,
    this.labelColor = Colors.black,
    this.valueColor = Colors.black, // Update constructor to accept status color
    this.labelFontSize = 11, // Update constructor to accept status color
    this.valueFontSize = 11, // Update constructor to accept status color
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color finalValueColor = valueColor ??
        Colors.black; // Use provided status color or default color

    // Determine color based on status value
    if (value.toString().toLowerCase() == 'pending' ||
        value.toString().toLowerCase() == 'medium') {
      finalValueColor = Colors.yellow;
    } else if (value.toString().toLowerCase() == 'open' ||
        value.toString().toLowerCase() == 'lower') {
      finalValueColor = Colors.green;
    } else if (value.toString().toLowerCase() == 'close' ||
        value.toString().toLowerCase() == 'higher') {
      finalValueColor = Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Align children to the top
        children: [
          Expanded(
            flex: 7,
            child: Text(
              label,
              style: TextStyle(
                fontSize: labelFontSize,
                fontWeight: FontWeight.bold,
                color: labelColor,
              ),
            ),
          ),
          Text(
            ' : ',
            style: TextStyle(fontSize: labelFontSize),
          ),
          Expanded(
            flex: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              // Align text to the left
              mainAxisAlignment: MainAxisAlignment.center,
              // Center text vertically
              children: [
                Text(
                  value == null || value.toString().isEmpty
                      ? "N/A"
                      : value.toString(),
                  style: TextStyle(
                    fontSize: valueFontSize,
                    color: finalValueColor, // Use current status color
                  ),
                ), // Apply status color
              ],
            ),
          ),
        ],
      ),
    );
  }
}
