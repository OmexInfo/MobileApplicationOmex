 import 'package:flutter/material.dart';
import 'package:get/get.dart';
 import '../../../../../common/responsive_helper.dart';
import '../controller/language_controller.dart';

class AddLanguageWidget extends StatefulWidget {
  const AddLanguageWidget({super.key});

  @override
  State<AddLanguageWidget> createState() => _AddLanguageWidgetState();
}

class _AddLanguageWidgetState extends State<AddLanguageWidget> {
  final LanguageController languageController = Get.put(LanguageController());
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
            key: languageController.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.red,
                      size: responsive.isTablet ? 32 : 24,
                    ),
                    SizedBox(width: responsive.isTablet ? 12 : 8),
                    Text(
                      "Add New Programming Language",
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
                  controller: languageController.languageFieldController,
                  style: TextStyle(fontSize: responsive.isTablet ? 18 : 16),
                  decoration: InputDecoration(
                    labelText:
                        "Enter Programming Language (e.g., Python, Java)",
                    labelStyle: TextStyle(
                      fontSize: responsive.isTablet ? 16 : 14,
                      color: Colors.black,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                      child: Icon(
                        Icons.code,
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
                      return 'Please enter a programming language';
                    }
                    if (value.length < 3) {
                      return 'Language name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: responsive.isTablet ? 32 : 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: languageController.addLanguage,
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
                      "Add Language",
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
