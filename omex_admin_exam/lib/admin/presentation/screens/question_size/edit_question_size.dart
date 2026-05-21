import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import 'controller/edit_question_size_controller.dart';

class EditQuestionSizeView extends StatelessWidget {
  const EditQuestionSizeView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditQuestionSizeController());

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(controller),
        body: Form(
          key: controller.formKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth =
                  constraints.maxWidth > 800 ? 800.0 : constraints.maxWidth;
              return Center(
                child: Container(
                  width: maxWidth,
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth > 600 ? 32 : 16,
                    vertical: 24,
                  ),
                  child: SingleChildScrollView(
                    child: Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeaderCard(controller.isLoading.value),
                          const SizedBox(height: 24),
                          _buildResponsiveFormField(
                            context: context,
                            label: 'MCQ Questions',
                            controller: controller.mcqController,
                            icon: Icons.radio_button_checked,
                            isLoading: controller.isLoading.value,
                          ),
                          const SizedBox(height: 16),
                          _buildResponsiveFormField(
                            context: context,
                            label: 'True / False Questions',
                            controller: controller.trueFalseController,
                            icon: Icons.check_box,
                            isLoading: controller.isLoading.value,
                          ),
                          const SizedBox(height: 16),
                          _buildResponsiveFormField(
                            context: context,
                            label: 'Question Only',
                            controller: controller.questionOnlyController,
                            icon: Icons.help_outline,
                            isLoading: controller.isLoading.value,
                          ),
                          const SizedBox(height: 32),
                          _buildSaveButton(controller),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(EditQuestionSizeController controller) {
    return AppBar(
      centerTitle: false,
      title: const Text(
        interviewQuestionSizeText, // From your strings constants
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: appBarColor, // From your color constants
      foregroundColor: appBarTextColor, // From your color constants
      elevation: 0,
      actions: [
        Obx(
          () => Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 1),
                ),
                child: Text(
                  controller.dataModeAdminPanelController.isAdminMode
                      ? 'DEVELOPMENT'
                      : 'LIVE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCard(bool isLoading) {
    if (isLoading) {
      return _buildShimmerEffect(
        isLoading,
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const SizedBox(height: 80), // Placeholder height
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Column(
        children: [
          Icon(Icons.quiz, color: Colors.white, size: 32),
          SizedBox(height: 8),
          Text(
            'Configure Question Sizes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            'Set the number of questions for each category',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(EditQuestionSizeController controller) {
    if (controller.isLoading.value) {
      return _buildShimmerEffect(
        true,
        Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: controller.saveQuestionSize,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Save Changes',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveFormField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isLoading,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth > 600;

        if (isLoading) {
          return _buildShimmerEffect(
            isLoading,
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Container(
                height: isWideScreen ? 80 : 120,
                width: double.infinity,
                color: Colors.white,
              ),
            ),
          );
        }

        if (isWideScreen) {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: primaryColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: _buildTextField(controller)),
                ],
              ),
            ),
          );
        } else {
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: primaryColor, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(controller),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  Widget _buildTextField(TextEditingController controller) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a size';
        }
        final intValue = int.tryParse(value.trim());
        if (intValue == null) {
          return 'Please enter a valid positive number';
        }
        return null;
      },
      cursorColor: Colors.red,
      decoration: InputDecoration(
        labelText: 'Enter size',
        labelStyle: TextStyle(color: Colors.black),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        prefixIcon: const Icon(Icons.numbers, color: primaryColor),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
      ),
    );
  }

  Widget _buildShimmerEffect(bool enabled, Widget child) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      enabled: enabled,
      child: child,
    );
  }
}
