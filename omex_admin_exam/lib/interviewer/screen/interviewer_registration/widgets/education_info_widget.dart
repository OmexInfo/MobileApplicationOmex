import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../controller/registration_controller.dart';
import '../../../model/education_model.dart';

class EducationInfoWidget extends StatefulWidget {
  const EducationInfoWidget({super.key});

  @override
  State<EducationInfoWidget> createState() => _EducationInfoWidgetState();
}

class _EducationInfoWidgetState extends State<EducationInfoWidget> {
  final controller = Get.find<RegistrationController>();
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.school, color: Colors.red[700], size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    "Education",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  FloatingActionButton.small(
                    onPressed: () {
                      controller.educations.add(EducationModel());
                    },
                    backgroundColor: Colors.red[600],
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (controller.educations.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No education details added",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        textAlign: TextAlign.center,
                        "Click the + button to add your education details",
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              ...controller.educations.asMap().entries.map(
                (entry) => educationFields(entry.key, entry.value),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget educationFields(int index, EducationModel edu) {
    final controller = Get.find<RegistrationController>();
    final courseController = TextEditingController(text: edu.course);
    final instituteController = TextEditingController(text: edu.institute);
    final cgpaController = TextEditingController(text: edu.cgpa);
    final yearController = TextEditingController(text: edu.year);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "Education ${index + 1}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red[800],
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  controller.educations.removeAt(index);
                  controller.educations.refresh();
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),
          textFieldWithInitial(
            controller: courseController,
            "Course",
            (v) => edu.course = v,
          ),
          const SizedBox(height: 12),
          textFieldWithInitial(
            controller: instituteController,
            "Institute",
            (v) => edu.institute = v,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: textFieldWithInitial(
                  "CGPA",
                  (v) => edu.cgpa = v,
                  controller: cgpaController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                    LengthLimitingTextInputFormatter(4),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: textFieldWithInitial(
                  "Passing Year",
                  (v) => edu.year = v,
                  controller: yearController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget textFieldWithInitial(
    String label,
    void Function(String) onChanged, {
    TextInputType keyboardType = TextInputType.text,
    required TextEditingController controller,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black),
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
          borderSide: BorderSide(color: Colors.red[600]!, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      onChanged: onChanged,
      validator: _required,
    );
  }

  String? _required(String? val) =>
      (val == null || val.isEmpty) ? 'This field is required' : null;
}
