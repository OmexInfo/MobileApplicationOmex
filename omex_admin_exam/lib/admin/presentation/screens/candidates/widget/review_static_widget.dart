import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/candidate_history_controller.dart';
import 'section_container_widget.dart';

class ReviewStatisticsWidget extends StatelessWidget {
  final CandidateHistoryController controller;

  const ReviewStatisticsWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      icon: Icons.analytics,
      title: 'Review Statistics',
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Obx(() {
          final correct = controller.correctCount.value;
          final incorrect = controller.incorrectCount.value;
          final total = controller.totalCount.value;
          final accuracy = total > 0 ? (correct / total) * 100 : 0.0;

          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _statItem(Icons.check_circle, 'Correct', '$correct', Colors.green),
                  Container(height: 60, width: 1, color: Colors.grey[300]),
                  _statItem(Icons.cancel, 'Incorrect', '$incorrect', Colors.red),
                  Container(height: 60, width: 1, color: Colors.grey[300]),
                  _statItem(Icons.assessment, 'Total', '$total', Colors.blue),
                ],
              ),
              const SizedBox(height: 10),
              // Progress Bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Accuracy Rate', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700])),
                      Text('${accuracy.toStringAsFixed(1)}%',
                          style: TextStyle(fontWeight: FontWeight.bold, color: _getColor(accuracy))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: total > 0 ? accuracy / 100 : 0,
                      minHeight: 8,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(_getColor(accuracy)),
                    ),
                  ),
                ],
              )
            ],
          );
        }),
      ),
    );
  }

  Color _getColor(double accuracy) => accuracy >= 70 ? Colors.green : accuracy >= 50 ? Colors.orange : Colors.red;

  Widget _statItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}