import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../admin/controller/data_mode_controller.dart';
import '../../../../core/common/utils.dart';
import '../../../controller/registration_controller.dart';
import '../../../model/language_model.dart';
import 'registration_input_field.dart';
import 'section_card_widget.dart';

class ProfessionalInfoWidget extends StatefulWidget {
  const ProfessionalInfoWidget({super.key});

  @override
  State<ProfessionalInfoWidget> createState() => _ProfessionalInfoWidgetState();
}

class _ProfessionalInfoWidgetState extends State<ProfessionalInfoWidget> {
  final controller = Get.put(RegistrationController());
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final DataModeInterviewPanelController dataModeInterviewPanelController = Get.put(
    DataModeInterviewPanelController(),
  );
  CollectionReference get languagesCollection => FirebaseFirestore.instance
      .collection(dataModeInterviewPanelController.mainAdminRootName)
      .doc('programming_languages')
      .collection("languages");
  CollectionReference get expLevelCollection => FirebaseFirestore.instance
      .collection(dataModeInterviewPanelController.mainAdminRootName)
      .doc('experience_levels')
      .collection("levels");
  @override
  Widget build(BuildContext context) {
    return SectionCardWidget(
      title: "Professional Information",
      icon: Icons.work,
      children: [
        languageDropdown(),
        SizedBox(height: spaceBWField * 2),
        experienceLevelDropdown(),
        const SizedBox(height: spaceBWField * 2),
        RegistrationInputField(
          controller: controller.totalExpController,
          label: "Total Work Experience (in years)",
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          maxChar: 4,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            TextInputFormatter.withFunction((oldValue, newValue) {
              if (newValue.text.contains('..') ||
                  newValue.text.split('.').length > 2) {
                return oldValue;
              }
              return newValue;
            }),
          ],
        ),
      ],
    );
  }

  Widget languageDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: languagesCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorWidget("Error loading languages");
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return loadingWidget();
        }

        final docs = snapshot.data!.docs;

        final languages =
            docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Language(
                languageId: data['language_id'] ?? 'Please Select Language',
                name: data['name'],
                addedBy: data['added_by'],
                /*createdAt: DateFormat(
                  'dd-MM-yyyy HH:mm:ss',
                ).parse(data['created_at']),
                updatedAt: DateFormat(
                  'dd-MM-yyyy HH:mm:ss',
                ).parse(data['updated_at']),*/
              );
            }).toList();

        if (controller.selectedLanguage.value == null) {
          controller.selectedLanguage.value = languages.first;
          controller.langName.value = languages.first.name;
          controller.languageId.value = languages.first.languageId;
          controller.selectedLanguageDocId = docs.first.id;
        }

        return DropdownButtonFormField<Language>(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            labelText: "Select Programming Language",
            labelStyle: TextStyle(color: Colors.black),
            prefixIcon: Icon(Icons.code),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red,width: 2),
            ),
          ),
          value: controller.selectedLanguage.value,
          validator:
              (value) => value == null ? 'Please select a language' : null,
          items:
              languages.map((language) {
                return DropdownMenuItem<Language>(
                  value: language,
                  child: Text(language.name, style: TextStyle(fontSize: 16)),
                  onTap: () {
                    controller.selectedLanguageDocId = language.languageId;
                  },
                );
              }).toList(),
          onChanged: (value) {
            if (value != null) {
              controller.selectedLanguage.value = value;
              controller.languageId.value = value.languageId;
              controller.langName.value = value.name;
            }
          },
        );
      },
    );
  }

  Widget experienceLevelDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: expLevelCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorWidget("Error loading experience level");
        }
        if (!snapshot.hasData) {
          return loadingWidget();
        }
        final docs = snapshot.data!.docs;
        controller.experienceLevel.value = docs.first["add_levels"];

        return DropdownButtonFormField<String>(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            labelText: "Select Experience Level",
            labelStyle: TextStyle(color: Colors.black),

            prefixIcon: Icon(Icons.code),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red,width: 2),
            ),
          ),
          value: controller.experienceLevel.value,
          validator:
              (value) => value == null ? 'Please Experience Level' : null,
          items:
              docs.map((doc) {
                return DropdownMenuItem<String>(
                  value: doc['add_levels'],
                  child: Text(
                    doc['add_levels'],
                    style: TextStyle(fontSize: 16),
                  ),
                  onTap: () => controller.selectedExpLevelDocId = doc.id,
                );
              }).toList(),
          onChanged: (value) {
            controller.experienceLevel.value = value!;
          },
        );
      },
    );
  }

  Widget loadingWidget() {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Text("Loading...", style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget errorWidget(String message) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red),
          SizedBox(width: 8),
          Text(message, style: TextStyle(color: Colors.red[700])),
        ],
      ),
    );
  }
}
