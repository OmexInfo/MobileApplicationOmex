import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';

class CustomApproveVisibilityWidget extends StatelessWidget {
  bool isShowWidget = false;
  bool isApproved = false;

  CustomApproveVisibilityWidget({Key? key, required this.isShowWidget, required this.isApproved}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: isShowWidget,
      child: Expanded(
          child: IconButton(
        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
        icon: (isApproved) ? const Icon(Icons.thumb_down) : const Icon(Icons.thumb_up),
        onPressed: () {},
      )),
    );
  }
}
