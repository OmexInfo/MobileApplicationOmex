import 'package:flutter/material.dart';

import '../../../../../common/device_type_utils.dart';

class QuestionSectionCardWidget extends StatefulWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const QuestionSectionCardWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  State<QuestionSectionCardWidget> createState() => _QuestionSectionCardWidgetState();
}

class _QuestionSectionCardWidgetState extends State<QuestionSectionCardWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // constraints: BoxConstraints(maxWidth: cardMaxWidth),
      child: Card(
        elevation: DeviceUtils.isTablet(context) ? 6 : 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            DeviceUtils.isTablet(context) ? 16 : 12,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(DeviceUtils.isTablet(context) ? 32 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.icon,
                    color: Colors.red,
                    size: DeviceUtils.isTablet(context) ? 28 : 24,
                  ),
                  SizedBox(width: DeviceUtils.isTablet(context) ? 12 : 8),
                  Flexible(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: DeviceUtils.isTablet(context) ? 20 : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: DeviceUtils.isTablet(context) ? 24 : 16),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}
