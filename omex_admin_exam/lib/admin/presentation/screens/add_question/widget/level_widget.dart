import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/question_section_card_widget.dart';

import '../../../../../common/device_type_utils.dart';
import '../controller/add_question_controller.dart';

class LevelWidget extends StatefulWidget {
  const LevelWidget({super.key});

  @override
  State<LevelWidget> createState() => _LevelWidgetState();
}

class _LevelWidgetState extends State<LevelWidget> {
  final AddQuestionController addQuestionController = Get.put(
    AddQuestionController(),
  );

  @override
  Widget build(BuildContext context) {
    return QuestionSectionCardWidget(
      title: 'Experience Levels',
      icon: Icons.bar_chart,
      child: StreamBuilder(
        stream: addQuestionController.levelCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return errorWidget("Error loading levels");
          }
          if (!snapshot.hasData) {
            return _buildLoadingWidget();
          }
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Container(
              padding: EdgeInsets.all(DeviceUtils.isTablet(context) ? 24 : 16),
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
                    Icons.info_outline,
                    color: Colors.red.shade600,
                    size: DeviceUtils.isTablet(context) ? 24 : 20,
                  ),
                  SizedBox(width: DeviceUtils.isTablet(context) ? 12 : 8),
                  Expanded(
                    child: Text(
                      "No experience levels available. Please add levels first.",
                      style: TextStyle(
                        color: Colors.red.shade600,
                        fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Select experience levels (multiple selection allowed):",
                style: TextStyle(
                  fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: DeviceUtils.isTablet(context) ? 16 : 12),
              Wrap(
                spacing: DeviceUtils.isTablet(context) ? 12 : 8,
                runSpacing: DeviceUtils.isTablet(context) ? 12 : 8,
                children:
                docs.map((doc) {
                  final level = doc['add_levels'] as String;
                  final isSelected = addQuestionController.selectedLevels
                      .contains(level);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          addQuestionController.selectedLevels.remove(level);
                        } else {
                          addQuestionController.selectedLevels.add(level);
                        }
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: DeviceUtils.isTablet(context) ? 16 : 12,
                        vertical: DeviceUtils.isTablet(context) ? 12 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.red : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(
                          DeviceUtils.isTablet(context) ? 12 : 8,
                        ),
                        border: Border.all(
                          color:
                          isSelected ? Colors.red : Colors.red.shade300,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        level,
                        style: TextStyle(
                          color:
                          isSelected ? Colors.white : Colors.red.shade700,
                          fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                          fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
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
  Widget _buildLoadingWidget() {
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
}
