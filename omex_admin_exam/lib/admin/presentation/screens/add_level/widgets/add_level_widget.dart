 import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/responsive_helper.dart';
 import '../controller/level_controller.dart';

class AddLevelWidget extends StatefulWidget {
  const AddLevelWidget({super.key});

  @override
  State<AddLevelWidget> createState() => _AddLevelWidgetState();
}

class _AddLevelWidgetState extends State<AddLevelWidget> {

  final LevelController levelController = Get.put(LevelController());

  late final responsive = ResponsiveHelper(context);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 20,
        vertical: responsive.isTablet ? 32 : 20,
      ),
      child: Card(
        elevation: responsive.isTablet ? 6 : 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: EdgeInsets.all(responsive.isTablet ? 32 : 20),
          child: Form(
            key: levelController.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.red,
                      size: responsive.isTablet ? 28 : 24,
                    ),
                    SizedBox(width: responsive.isTablet ? 12 : 8),
                    Text(
                      "Add New Experience Level",
                      style: TextStyle(
                        fontSize: responsive.isTablet ? 24 : 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: responsive.isTablet ? 24 : 16),
                TextFormField(
                  controller: levelController.levelFieldController,
                  style: TextStyle(fontSize: responsive.isTablet ? 18 : 16),
                  decoration: InputDecoration(
                    labelText:
                        "Enter Experience Level (e.g., Beginner, Intermediate)",
                    labelStyle: TextStyle(
                      fontSize: responsive.isTablet ? 16 : 14,
                      color: Colors.black,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                      child: Icon(
                        Icons.trending_up,
                        color: Colors.red,
                        size: responsive.isTablet ? 28 : 24,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.red),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.red.shade50,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: responsive.isTablet ? 20 : 16,
                      vertical: responsive.isTablet ? 20 : 16,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an experience level';
                    }
                    if (value.length < 3) {
                      return 'Level name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: responsive.isTablet ? 32 : 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: levelController.addLevel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: EdgeInsets.symmetric(
                        vertical: responsive.isTablet ? 20 : 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: responsive.isTablet ? 3 : 2,
                    ),
                    child: Text(
                      "Add Level",
                      style: TextStyle(
                        fontSize: responsive.isTablet ? 18 : 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
