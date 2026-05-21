import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:omex_admin_exam/core/utils/custom_snackbar.dart';

import '../../../../core/constants/color.dart';
import '../../../controller/data_mode_controller.dart';

class EditQuestionScreen extends StatefulWidget {
  const EditQuestionScreen({super.key});

  @override
  _EditQuestionScreenState createState() => _EditQuestionScreenState();
}

class _EditQuestionScreenState extends State<EditQuestionScreen> {
  String? selectedLanguage;
  String? selectedLanguageDocId;
  List<String> selectedLevels = [];
  List<String> selectedLevelDocIds = [];
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final TextEditingController questionController = TextEditingController();
  final TextEditingController option1Controller  = TextEditingController();
  final TextEditingController option2Controller  = TextEditingController();
  final TextEditingController option3Controller  = TextEditingController();
  final TextEditingController option4Controller  = TextEditingController();

  String? selectedQuestionType;
  String? correctOption;
  bool? isTrue;

  CollectionReference get languagesCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('programming_languages')
      .collection("languages");

  CollectionReference get levelCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('experience_levels')
      .collection("levels");

  CollectionReference get questionsCollection => FirebaseFirestore.instance
      .collection(dataModeAdminPanelController.mainAdminRootName)
      .doc('questions')
      .collection('question');

  late String questionId;
  late Map<String, dynamic> questionData;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;

    questionId = args['questionId'];
    questionData = Map<String, dynamic>.from(args['questionData']);

    selectedLanguage = questionData['language'];

    var levelData = questionData['levels'];
    if (levelData is String) {
      selectedLevels = [levelData];
    } else if (levelData is List) {
      selectedLevels = List<String>.from(levelData);
    }

    selectedQuestionType = questionData['question_type'];

    questionController.text = questionData['question_text'] ?? '';

    if (selectedQuestionType == 'mcq') {
      List options = questionData['options'] ?? [];
      if (options.length >= 4) {
        option1Controller.text = options[0] ?? '';
        option2Controller.text = options[1] ?? '';
        option3Controller.text = options[2] ?? '';
        option4Controller.text = options[3] ?? '';
      }

      correctOption = questionData['correct_option'];
    } else if (selectedQuestionType == 'true_false') {
      isTrue = questionData['correct_answer'] ?? true;
    }
  }

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    questionController.dispose();
    option1Controller.dispose();
    option2Controller.dispose();
    option3Controller.dispose();
    option4Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          centerTitle: false,
          title: Text("Edit Question", style: TextStyle(fontWeight: FontWeight.w600)),
          backgroundColor: appBarColor,
          foregroundColor: appBarTextColor,
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    title: 'Choose languages',
                    icon: Icons.code,
                    child: languageDropdown(),
                  ),
                  SizedBox(height: 20),
                  _buildSectionCard(
                    title: 'Experience level',
                    icon: Icons.bar_chart,
                    child: levelDropdown1(),
                  ),
                  SizedBox(height: 20),
                  _buildSectionCard(
                    title: 'Question Type',
                    icon: Icons.quiz,
                    child: questionTypeOption(),
                  ),
                  SizedBox(height: 10),
                  _buildQuestionContent(),
                  SizedBox(height: 10),
                  updateButton(),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required IconData icon, required Widget child}) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: primaryColor, size: 24),
                SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget languageDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: languagesCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorWidget("Error loading languages");
        }
        if (!snapshot.hasData) {
          return _buildLoadingWidget();
        }
        final docs = snapshot.data!.docs;
        return DropdownButtonFormField<String>(
          decoration: _buildInputDecoration(
            labelText: "Select Programming Language",
            prefixIcon: Icons.code,
          ),
          value: selectedLanguage,
          validator: (value) => value == null ? 'Please select a language' : null,
          items:
              docs
                  .map((doc) {
                    final name = doc['name'] as String?;
                    if (name == null) return null;
                    return DropdownMenuItem<String>(
                      value: name,
                      child: Text(name, style: TextStyle(fontSize: 16)),
                      onTap: () => selectedLanguageDocId = doc.id,
                    );
                  })
                  .whereType<DropdownMenuItem<String>>()
                  .toList(),
          onChanged: (value) => setState(() => selectedLanguage = value),
          isExpanded: true,
        );
      },
    );
  }

  Widget levelDropdown1() {
    return StreamBuilder(
      stream: levelCollection.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return errorWidget("Error loading levels");
        }
        if (!snapshot.hasData) {
          return _buildLoadingWidget();
        }
        final docs = snapshot.data!.docs;

        return Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children:
              docs.map((doc) {
                final levelName = doc['add_levels'];
                final isSelected = selectedLevels.contains(levelName);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedLevels.remove(levelName);
                        selectedLevelDocIds.remove(doc.id);
                      } else {
                        selectedLevels.add(levelName);
                        selectedLevelDocIds.add(doc.id);
                      }
                    });
                  },
                  child: Chip(
                    label: Text(
                      levelName,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    backgroundColor: isSelected ? primaryColor : Colors.grey[200],
                    side: BorderSide(
                      color: isSelected ? primaryColor : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                    elevation: isSelected ? 2 : 0,
                    shadowColor: isSelected ? primaryColor.withValues(alpha: 0.3) : null,
                    deleteIcon:
                        isSelected ? Icon(Icons.check, size: 18, color: Colors.white) : null,
                    onDeleted:
                        isSelected
                            ? () {
                              setState(() {
                                selectedLevels.remove(levelName);
                                selectedLevelDocIds.remove(doc.id);
                              });
                            }
                            : null,
                  ),
                );
              }).toList(),
        );
      },
    );
  }

  Widget questionTypeOption() {
    return Column(
      children: [
        _buildRadioTile(
          title: 'Multiple Choice Question',
          subtitle: 'Question with 4 options',
          value: 'mcq',
          icon: Icons.radio_button_checked,
        ),
        _buildRadioTile(
          title: 'True/False Question',
          subtitle: 'Question with true or false answer',
          value: 'true_false',
          icon: Icons.check_circle_outline,
        ),
        _buildRadioTile(
          title: 'Open Question',
          subtitle: 'Question without predefined answers',
          value: 'question_only',
          icon: Icons.short_text,
        ),
      ],
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String subtitle,
    required String value,
    required IconData icon,
  }) {
    bool isSelected = selectedQuestionType == value;

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? primaryColor : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
        color: isSelected ? primaryColor.withValues(alpha: 0.05) : Colors.white,
      ),
      child: RadioListTile<String>(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? primaryColor : Colors.grey[800],
              ),
            ),
          ],
        ),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        value: value,
        groupValue: selectedQuestionType,
        activeColor: primaryColor,
        onChanged: (value) => setState(() => selectedQuestionType = value),
      ),
    );
  }

  Widget _buildQuestionContent() {
    if (selectedQuestionType == 'mcq') {
      return mcqField();
    } else if (selectedQuestionType == 'true_false') {
      return trueFalseFields();
    } else if (selectedQuestionType == 'question_only') {
      return questionOnlyField();
    } else {
      return Container();
    }
  }

  Widget mcqField() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, color: primaryColor, size: 24),
                SizedBox(width: 12),
                Text(
                  "Question Content",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.multiline,
              maxLines: null,
              minLines: 3,
              controller: questionController,
              decoration: _buildInputDecoration(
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
            SizedBox(height: 20),
            Text(
              "Answer Options",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[800]),
            ),
            SizedBox(height: 12),
            _buildOptionField(0, option1Controller),
            _buildOptionField(1, option2Controller),
            _buildOptionField(2, option3Controller),
            _buildOptionField(3, option4Controller),
            SizedBox(height: 16),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: _buildInputDecoration(
                labelText: "Select Correct Answer",
                prefixIcon: Icons.check_circle,
              ),
              value: correctOption,
              validator: (value) => value == null ? 'Please select the correct option' : null,
              items: [
                if (option1Controller.text.isNotEmpty)
                  DropdownMenuItem(
                    value: option1Controller.text,
                    child: Text(option1Controller.text, overflow: TextOverflow.ellipsis),
                  ),
                if (option2Controller.text.isNotEmpty)
                  DropdownMenuItem(
                    value: option2Controller.text,
                    child: Text(option2Controller.text, overflow: TextOverflow.ellipsis),
                  ),
                if (option3Controller.text.isNotEmpty)
                  DropdownMenuItem(
                    value: option3Controller.text,
                    child: Text(option3Controller.text, overflow: TextOverflow.ellipsis),
                  ),
                if (option4Controller.text.isNotEmpty)
                  DropdownMenuItem(
                    value: option4Controller.text,
                    child: Text(option4Controller.text, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => correctOption = value),
              isExpanded: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionField(int index, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: TextFormField(
        keyboardType: TextInputType.multiline,
        maxLines: null,
        controller: controller,
        decoration: _buildInputDecoration(
          labelText: "Option ${index + 1}",
          prefixIcon: Icons.radio_button_unchecked,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter Option ${index + 1}';
          }
          if (value.trim().length < 2) {
            return 'Option must be at least 2 characters long';
          }
          return null;
        },
      ),
    );
  }

  Widget trueFalseFields() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, color: primaryColor, size: 24),
                SizedBox(width: 12),
                Text(
                  "Question Content",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.multiline,
              maxLines: null,
              minLines: 3,
              controller: questionController,
              decoration: _buildInputDecoration(
                labelText: "Enter your question...",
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
            SizedBox(height: 20),
            Text(
              "Select Answer",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[800]),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isTrue == true ? primaryColor : Colors.grey[300]!,
                        width: isTrue == true ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: isTrue == true ? primaryColor.withValues(alpha: 0.05) : Colors.white,
                    ),
                    child: RadioListTile<bool>(
                      title: Text('True'),
                      value: true,
                      groupValue: isTrue,
                      activeColor: primaryColor,
                      onChanged: (bool? value) => setState(() => isTrue = value),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isTrue == false ? primaryColor : Colors.grey[300]!,
                        width: isTrue == false ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: isTrue == false ? primaryColor.withValues(alpha: 0.05) : Colors.white,
                    ),
                    child: RadioListTile<bool>(
                      title: Text('False'),
                      value: false,
                      groupValue: isTrue,
                      activeColor: primaryColor,
                      onChanged: (bool? value) => setState(() => isTrue = value),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //Widget _buildActionButtons(AllInformationController controller) {
  //     return Row(
  //       children: [
  //         Expanded(
  //           child: GestureDetector(
  //             onTap: () async {
  //               String? approverName = await _showApproverDialog(context, "Approve");
  //               if (approverName != null && approverName.isNotEmpty) {
  //                 controller.addInterviewerData.doc(controller.docId).update({
  //                   'verification_status': 'in_progress',
  //                   'application_review_by': approverName,
  //                   'application_review_timestamp': FieldValue.serverTimestamp(),
  //                 });
  //                 _send.sendNotificationToInterviewer(
  //                   controller.docId,
  //                   "Approved",
  //                   "HR has approved your registration. Please start the exam.",
  //                 );
  //               }
  //             },
  //             child: Container(
  //               padding: EdgeInsets.all(16),
  //               decoration: BoxDecoration(
  //                 color: Colors.green,
  //                 borderRadius: BorderRadius.circular(12),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.grey.withValues(alpha: 0.2),
  //                     blurRadius: 4,
  //                     offset: Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Icon(Icons.check, color: Colors.white, size: 24),
  //                   SizedBox(width: 8),
  //                   Flexible(
  //                     child: Text(
  //                       "Approve",
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 16,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //         SizedBox(width: 12),
  //         Expanded(
  //           child: GestureDetector(
  //             onTap: () async {
  //               String? approverName = await _showApproverDialog(context, "Reject");
  //               if (approverName != null && approverName.isNotEmpty) {
  //                 controller.addInterviewerData.doc(controller.docId).update({
  //                   'verification_status': 'rejected',
  //                   'approved_by': approverName,
  //                   'approved_timestamp': FieldValue.serverTimestamp(),
  //                 });
  //                 _send.sendNotificationToInterviewer(
  //                   controller.docId,
  //                   "Rejected",
  //                   "Your interview registration is rejected by HR. Please contact HR or Administrator.",
  //                 );
  //                 SnackbarUtil.show(
  //                   title: 'Application Rejected',
  //                   message: 'The candidate application has been rejected.',
  //                   backgroundColor: Colors.redAccent,
  //                 );
  //               }
  //             },
  //             child: Container(
  //               padding: EdgeInsets.all(16),
  //               decoration: BoxDecoration(
  //                 color: Colors.red,
  //                 borderRadius: BorderRadius.circular(12),
  //                 boxShadow: [
  //                   BoxShadow(
  //                     color: Colors.grey.withValues(alpha: 0.2),
  //                     blurRadius: 4,
  //                     offset: Offset(0, 2),
  //                   ),
  //                 ],
  //               ),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Icon(Icons.close, color: Colors.white, size: 24),
  //                   SizedBox(width: 8),
  //                   Flexible(
  //                     child: Text(
  //                       "Reject",
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 16,
  //                       ),
  //                       overflow: TextOverflow.ellipsis,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   }

  Widget questionOnlyField() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.help_outline, color: primaryColor, size: 24),
                SizedBox(width: 12),
                Text(
                  "Question Content",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.multiline,
              maxLines: null,
              minLines: 3,
              controller: questionController,
              decoration: _buildInputDecoration(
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
          ],
        ),
      ),
    );
  }

  Widget updateButton() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: saveQuestion,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: buttonTextColor,
            elevation: 2,
            shadowColor: primaryColor.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.save, size: 20, color: Colors.white),
              SizedBox(width: 8),
              Text("Update Question", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String labelText, required IconData prefixIcon}) {
    return InputDecoration(
      labelText: labelText,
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
      fillColor: Colors.grey[50],
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
          Expanded(child: Text(message, style: TextStyle(color: Colors.red[700]))),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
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

  Future<void> saveQuestion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedLevels.isEmpty) {
      SnackbarUtil.show(
        title: "Error",
        message: "Please select at least one experience level.",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (selectedQuestionType == 'mcq' && correctOption == null) {
      SnackbarUtil.show(
        title: "Error",
        message: "Please select the correct option.",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (selectedQuestionType == 'true_false' && isTrue == null) {
      SnackbarUtil.show(
        title: "Error",
        message: "Please select True or False.",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    Map<String, dynamic> updatedQuestionData = {
      'language': selectedLanguage,
      'levels': selectedLevels,
      'question_type': selectedQuestionType,
      'question_text': questionController.text.trim(),
      'added_by': FirebaseAuth.instance.currentUser!.email,
      'updated_at': FieldValue.serverTimestamp(),
    };

    if (selectedQuestionType == 'mcq') {
      updatedQuestionData['options'] = [
        option1Controller.text.trim(),
        option2Controller.text.trim(),
        option3Controller.text.trim(),
        option4Controller.text.trim(),
      ];
      updatedQuestionData['correct_option'] = correctOption;
    } else if (selectedQuestionType == 'true_false') {
      updatedQuestionData['correct_answer'] = isTrue;
      updatedQuestionData.remove('options');
      updatedQuestionData.remove('correct_option');
    } else if (selectedQuestionType == 'question_only') {
      updatedQuestionData.remove('options');
      updatedQuestionData.remove('correct_option');
      updatedQuestionData.remove('correct_answer');
    }

    try {
      await questionsCollection.doc(questionId).update(updatedQuestionData);

      SnackbarUtil.show(
        title: "Success",
        message: "Question updated successfully!",
        backgroundColor: Colors.green,
      );
      Navigator.of(context).pop();
    } catch (e) {
      SnackbarUtil.show(
        title: "Error",
        message: "Failed to update question: ${e.toString()}",
        backgroundColor: Colors.redAccent,
      );
    }
  }
}
