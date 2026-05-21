import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import 'controller/edit_interview_timer_controller.dart';

class EditInterviewTimerScreen extends StatelessWidget {
  const EditInterviewTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditInterviewTimerController());

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: _buildAppBar(controller),
        body: LayoutBuilder(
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
                child: Obx(
                  () =>
                      controller.isLoading.value
                          ? _buildShimmer()
                          : SingleChildScrollView(
                            child: Form(
                              key: controller.formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHeaderCard(),
                                  const SizedBox(height: 24),
                                  _buildInputCard(controller),
                                  const SizedBox(height: 32),
                                  _buildSaveButton(controller),
                                ],
                              ),
                            ),
                          ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  AppBar _buildAppBar(EditInterviewTimerController controller) {
    return AppBar(
      centerTitle: false,
      title: const Text(
        interviewTimerSizeText,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: appBarColor,
      foregroundColor: appBarTextColor,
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

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Column(
        children: [
          Icon(Icons.timer, color: Colors.white, size: 32),
          SizedBox(height: 8),
          Text(
            'Configure Exam Timer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          Text(
            'Set the duration (in minutes) for the interview exam',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(EditInterviewTimerController controller) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: primaryColor, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'Exam Duration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller.minutesController,
              keyboardType: TextInputType.number,
              autofocus: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter duration in minutes';
                }
                final intValue = int.tryParse(value.trim());
                if (intValue == null || intValue <= 0) {
                  return 'Please enter a valid positive number';
                }
                return null;
              },
              cursorColor: primaryColor,
              decoration: InputDecoration(
                labelText: 'Enter minutes',
                labelStyle: const TextStyle(color: Colors.black54),
                suffixText: 'min',
                suffixStyle: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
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
                prefixIcon: Icon(Icons.numbers, color: primaryColor),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(EditInterviewTimerController controller) {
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
      child: ElevatedButton.icon(
        onPressed: controller.saveTimer,
        icon: const Icon(Icons.save_alt, color: Colors.white),
        label: const Text(
          'Save Timer',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 130,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ],
      ),
    );
  }
}
