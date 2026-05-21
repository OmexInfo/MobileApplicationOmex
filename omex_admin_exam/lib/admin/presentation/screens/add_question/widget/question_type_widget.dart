import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/admin/presentation/screens/add_question/widget/question_section_card_widget.dart';

import '../../../../../common/device_type_utils.dart';
import '../controller/add_question_controller.dart';

class QuestionTypeWidget extends StatefulWidget {
  const QuestionTypeWidget({super.key});

  @override
  State<QuestionTypeWidget> createState() => _QuestionTypeWidgetState();
}

class _QuestionTypeWidgetState extends State<QuestionTypeWidget> {
  final AddQuestionController addQuestionController = Get.put(
    AddQuestionController(),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        QuestionSectionCardWidget(
          title: 'Question Type',
          icon: Icons.quiz_outlined,
          child: Column(
            children: [
              radioTile(
                title: 'Multiple Choice Question',
                subtitle: 'Question with 4 options',
                value: 'mcq',
              ),
              SizedBox(height: DeviceUtils.isTablet(context) ? 16 : 12),
              radioTile(
                title: 'True/False Question',
                subtitle: 'Question with true or false answer',
                value: 'true_false',
              ),
              SizedBox(height: DeviceUtils.isTablet(context) ? 16 : 12),
              radioTile(
                title: 'Open Question',
                subtitle: 'Question without predefined answers',
                value: 'question_only',
              ),
            ],
          ),
        ),
        SizedBox(height: DeviceUtils.isTablet(context) ? 24 : 16),
        questionContent(),
      ],
    );
  }

  Widget questionContent() {
    Widget content;
    String title;
    IconData icon;

    switch (addQuestionController.selectedQuestionType) {
      case 'mcq':
        content = mcqField();
        title = 'Multiple Choice Question';
        icon = Icons.radio_button_checked;
        break;
      case 'true_false':
        content = trueFalseFields();
        title = 'True/False Question';
        icon = Icons.check_circle_outline;
        break;
      case 'question_only':
        content = questionOnlyField();
        title = 'Open Question';
        icon = Icons.short_text;
        break;
      default:
        content = Container();
        title = 'Question Content';
        icon = Icons.help_outline;
    }

    return QuestionSectionCardWidget(title: title, icon: icon, child: content);
  }

  Widget radioTile({
    required String title,
    required String subtitle,
    required String value,
  }) {
    bool isSelected = addQuestionController.selectedQuestionType == value;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? Colors.red : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(
          DeviceUtils.isTablet(context) ? 12 : 8,
        ),
        color: isSelected ? Colors.red.shade50 : Colors.white,
      ),
      child: RadioListTile<String>(
        contentPadding: EdgeInsets.symmetric(
          horizontal: DeviceUtils.isTablet(context) ? 20 : 16,
          vertical: DeviceUtils.isTablet(context) ? 12 : 8,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.red : Colors.grey.shade800,
                  fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: DeviceUtils.isTablet(context) ? 8 : 4),
          child: Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: DeviceUtils.isTablet(context) ? 14 : 12,
            ),
          ),
        ),
        value: value,
        groupValue: addQuestionController.selectedQuestionType,
        activeColor: Colors.red,
        onChanged:
            (value) => setState(
              () => addQuestionController.selectedQuestionType = value,
            ),
      ),
    );
  }

  Widget mcqField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          keyboardType: TextInputType.multiline,
          maxLines: null,
          minLines: 3,
          controller: addQuestionController.questionController,
          style: TextStyle(fontSize: DeviceUtils.isTablet(context) ? 18 : 16),
          decoration: inputDecoration(
            labelText: "Enter your question",
            prefixIcon: Icons.help_outline,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter the question';
            }
            if (value.length < 10) {
              return 'Question must be at least 10 characters long';
            }
            return null;
          },
        ),
        SizedBox(height: DeviceUtils.isTablet(context) ? 24 : 16),
        Text(
          "Answer Options",
          style: TextStyle(
            fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: DeviceUtils.isTablet(context) ? 16 : 12),
        ...List.generate(4, (index) => optionField(index)),
        SizedBox(height: DeviceUtils.isTablet(context) ? 20 : 16),
        DropdownButtonFormField<String>(
          decoration: inputDecoration(
            labelText: "Select Correct Answer",
            prefixIcon: Icons.check_circle,
          ),
          style: TextStyle(
            fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
            color: Colors.black87,
          ),
          validator:
              (value) =>
                  value == null ? 'Please select the correct option' : null,
          items:
              [
                    addQuestionController.option1Controller.text.isNotEmpty
                        ? addQuestionController.option1Controller.text
                        : "Option 1",
                    addQuestionController.option2Controller.text.isNotEmpty
                        ? addQuestionController.option2Controller.text
                        : "Option 2",
                    addQuestionController.option3Controller.text.isNotEmpty
                        ? addQuestionController.option3Controller.text
                        : "Option 3",
                    addQuestionController.option4Controller.text.isNotEmpty
                        ? addQuestionController.option4Controller.text
                        : "Option 4",
                  ]
                  .map(
                    (label) => DropdownMenuItem(
                      value: label,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
                          ),
                        ),
                      ),
                    ),
                  )
                  .where(
                    (item) =>
                        item.value != "Option 1" &&
                        item.value != "Option 2" &&
                        item.value != "Option 3" &&
                        item.value != "Option 4",
                  )
                  .toList()
                  .toSet()
                  .toList(),
          onChanged:
              (value) =>
                  setState(() => addQuestionController.correctOption = value),
        ),
      ],
    );
  }

  Widget optionField(int index) {
    final controllers = [
      addQuestionController.option1Controller,
      addQuestionController.option2Controller,
      addQuestionController.option3Controller,
      addQuestionController.option4Controller,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: DeviceUtils.isTablet(context) ? 16 : 12),
      child: TextFormField(
        keyboardType: TextInputType.multiline,
        maxLines: null,
        controller: controllers[index],
        style: TextStyle(fontSize: DeviceUtils.isTablet(context) ? 18 : 16),
        decoration: inputDecoration(
          labelText: "Option ${index + 1}",
          prefixIcon: Icons.radio_button_unchecked,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter Option ${index + 1}';
          }
          return null;
        },
      ),
    );
  }

  // void _updateDropdownOptions() {
  //   setState(() {});
  // }
  Widget trueFalseFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          keyboardType: TextInputType.multiline,
          maxLines: null,
          minLines: 3,
          controller: addQuestionController.questionController,
          style: TextStyle(fontSize: DeviceUtils.isTablet(context) ? 18 : 16),
          decoration: inputDecoration(
            labelText: "Enter your question",
            prefixIcon: Icons.help_outline,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter the question';
            }
            if (value.length < 10) {
              return 'Question must be at least 10 characters long';
            }
            return null;
          },
        ),
        SizedBox(height: DeviceUtils.isTablet(context) ? 24 : 16),
        Text(
          "Select Answer",
          style: TextStyle(
            fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: DeviceUtils.isTablet(context) ? 16 : 12),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        addQuestionController.isTrue == true
                            ? Colors.red
                            : Colors.grey.shade300,
                    width: addQuestionController.isTrue == true ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(
                    DeviceUtils.isTablet(context) ? 12 : 8,
                  ),
                  color:
                      addQuestionController.isTrue == true
                          ? Colors.red.shade50
                          : Colors.white,
                ),
                child: RadioListTile<bool>(
                  title: Text(
                    'True',
                    style: TextStyle(
                      fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
                      fontWeight:
                          addQuestionController.isTrue == true
                              ? FontWeight.w600
                              : FontWeight.w500,
                      color:
                          addQuestionController.isTrue == true
                              ? Colors.red
                              : Colors.black87,
                    ),
                  ),
                  value: true,
                  groupValue: addQuestionController.isTrue,
                  activeColor: Colors.red,
                  onChanged:
                      (bool? value) =>
                          setState(() => addQuestionController.isTrue = value),
                ),
              ),
            ),
            SizedBox(width: DeviceUtils.isTablet(context) ? 16 : 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color:
                        addQuestionController.isTrue == false
                            ? Colors.red
                            : Colors.grey.shade300,
                    width: addQuestionController.isTrue == false ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(
                    DeviceUtils.isTablet(context) ? 12 : 8,
                  ),
                  color:
                      addQuestionController.isTrue == false
                          ? Colors.red.shade50
                          : Colors.white,
                ),
                child: RadioListTile<bool>(
                  title: Text(
                    'False',
                    style: TextStyle(
                      fontSize: DeviceUtils.isTablet(context) ? 18 : 16,
                      fontWeight:
                          addQuestionController.isTrue == false
                              ? FontWeight.w600
                              : FontWeight.w500,
                      color:
                          addQuestionController.isTrue == false
                              ? Colors.red
                              : Colors.black87,
                    ),
                  ),
                  value: false,

                  groupValue: addQuestionController.isTrue,
                  activeColor: Colors.red,
                  onChanged:
                      (bool? value) =>
                          setState(() => addQuestionController.isTrue = value),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget questionOnlyField() {
    return TextFormField(
      keyboardType: TextInputType.multiline,
      maxLines: null,
      minLines: 3,
      controller: addQuestionController.questionController,
      style: TextStyle(fontSize: DeviceUtils.isTablet(context) ? 18 : 16),
      decoration: inputDecoration(
        labelText: "Enter your question",
        prefixIcon: Icons.help_outline,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter the question';
        }
        return null;
      },
    );
  }

  InputDecoration inputDecoration({
    required String labelText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(
        fontSize: DeviceUtils.isTablet(context) ? 16 : 14,
        color: Colors.black,
      ),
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
