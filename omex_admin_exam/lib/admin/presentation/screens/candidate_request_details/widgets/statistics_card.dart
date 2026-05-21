import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/color.dart';
import '../controller/candidate_all_information_controller.dart';

class StatisticsCard extends StatelessWidget {
  final CandidateAllInformationController controller;

  const StatisticsCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                color: primaryColor.withValues(alpha: 0.1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.analytics, color: primaryColor, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      "Review Statistics",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 600) {
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _buildStatItem(icon: Icons.check_circle, label: 'Correct', value: controller.checkCount.value.toString(), color: Colors.green)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildStatItem(icon: Icons.cancel, label: 'Incorrect', value: controller.removeCount.value.toString(), color: Colors.red)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: _buildStatItem(icon: Icons.help_outline, label: 'Unchecked', value: (controller.totalQuestions.value - controller.checkCount.value - controller.removeCount.value).toString(), color: Colors.blue)),
                                const SizedBox(width: 16),
                                Expanded(child: _buildStatItem(icon: Icons.format_list_numbered, label: 'Total', value: controller.totalQuestions.value.toString(), color: Colors.orange)),
                              ],
                            ),
                          ],
                        );
                      } else {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Expanded(child: _buildStatItem(icon: Icons.check_circle, label: 'Correct', value: controller.checkCount.value.toString(), color: Colors.green)),
                            _buildVerticalDivider(),
                            Expanded(child: _buildStatItem(icon: Icons.cancel, label: 'Incorrect', value: controller.removeCount.value.toString(), color: Colors.red)),
                            _buildVerticalDivider(),
                            Expanded(child: _buildStatItem(icon: Icons.help_outline, label: 'Unchecked', value: (controller.totalQuestions.value - controller.checkCount.value - controller.removeCount.value).toString(), color: Colors.blue)),
                            _buildVerticalDivider(),
                            Expanded(child: _buildStatItem(icon: Icons.format_list_numbered, label: 'Total', value: controller.totalQuestions.value.toString(), color: Colors.orange)),
                          ],
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildProgressBar(controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({required IconData icon, required String label, required String value, required Color color}) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 12), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 60, width: 1, color: Colors.grey[300]);
  }

  Widget _buildProgressBar(CandidateAllInformationController controller) {
    final total = controller.checkCount.value + controller.removeCount.value;
    final accuracy = total > 0 ? (controller.checkCount.value / total) * 100 : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Accuracy Rate', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700])),
            Text('${accuracy.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.bold, color: accuracy >= 70 ? Colors.green : accuracy >= 50 ? Colors.orange : Colors.red)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total > 0 ? accuracy / 100 : 0,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(accuracy >= 70 ? Colors.green : accuracy >= 50 ? Colors.orange : Colors.red),
          minHeight: 8,
        ),
      ],
    );
  }
}
