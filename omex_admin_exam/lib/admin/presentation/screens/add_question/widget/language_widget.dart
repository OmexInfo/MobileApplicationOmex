import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/question_section_card_widget.dart';

import '../../../../../common/device_type_utils.dart';
import '../controller/add_question_controller.dart';

class LanguageWidget extends StatefulWidget {
  const LanguageWidget({super.key});

  @override
  State<LanguageWidget> createState() => _LanguageWidgetState();
}

class _LanguageWidgetState extends State<LanguageWidget> {
    final AddQuestionController addQuestionController = Get.put(
      AddQuestionController(),
    );

  @override
  Widget build(BuildContext context) {
    return  QuestionSectionCardWidget(
      title: 'Programming Language',
      icon: Icons.code,
      child: StreamBuilder<QuerySnapshot>(
        stream: addQuestionController.languagesCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return errorWidget("Error loading languages");
          }
          if (!snapshot.hasData) {
            return loadingWidget();
          }
          final docs = snapshot.data!.docs;
          return DropdownButtonFormField<String>(
            isDense: true,
            isExpanded: true,
            decoration: inputDecoration(
              labelText: "Select Programming Language",
              prefixIcon: Icons.code,
            ),
            style: TextStyle(
              fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
              color: Colors.black87,
            ),
            validator:
                (value) => value == null ? 'Please select a language' : null,
            items:
            docs.map((doc) {
              return DropdownMenuItem<String>(
                value: doc['name'],
                child: Text(
                  doc['name'],
                  style: TextStyle(
                    fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
                  ),
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap:
                    () =>
                addQuestionController.selectedLanguageDocId = doc.id,
              );
            }).toList(),
            onChanged:
                (value) => setState(
                  () => addQuestionController.selectedLanguage = value,
            ),
          );
        },
      )
    );
  }
  Widget errorWidget(String message) {
    return Container(
      padding: EdgeInsets.all(DeviceUtils.isTablet(context) ? 20 : 16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 8,
        ),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: DeviceUtils.isTablet(context) ? 24 : 20,
          ),
          SizedBox(width: DeviceUtils.isTablet(context) ? 12 : 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget loadingWidget() {
    return Container(
      padding: EdgeInsets.all(DeviceUtils.isTablet(context) ? 20 : 16),
      child: Row(
        children: [
          SizedBox(
            width: DeviceUtils.isTablet(context) ? 24 : 20,
            height: DeviceUtils.isTablet(context) ? 24 : 20,
            child: const CircularProgressIndicator(
              color: Colors.red,
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: DeviceUtils.isTablet(context) ? 12 : 8),
          Text(
            "Loading...",
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
  InputDecoration inputDecoration({
    required String labelText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(fontSize: DeviceUtils.isTablet(context) ? 16 : 14,color: Colors.black),
      prefixIcon: Icon(
        prefixIcon,
        color: Colors.red,
        size: DeviceUtils.isTablet(context) ? 28 : 24,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 10,
        ),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 10,
        ),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 10,
        ),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 10,
        ),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 10,
        ),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      filled: true,
      fillColor: Colors.red.shade50,
      contentPadding: EdgeInsets.symmetric(
        horizontal: DeviceUtils.isTablet(context) ? 20 : 16,
        vertical: DeviceUtils.isTablet(context) ? 20 : 16,
      ),
    );
  }

}
