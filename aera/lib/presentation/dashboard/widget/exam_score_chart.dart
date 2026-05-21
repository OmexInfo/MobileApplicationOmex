import 'package:aera/models/student_score_model.dart';
import 'package:aera/presentation/dashboard/widget/section_header.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:neubrutalism_ui/neubrutalism_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/theme/theme_controller.dart';

class ExamScoreChart extends StatelessWidget {
  ExamScoreChart({super.key});

  final DashboardController controller = Get.put(DashboardController());
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingStudentScores.value) {
        return _buildLoadingState();
      }

      if (controller.studentScores.isEmpty) {
        return _buildEmptyState();
      }

      final examData = buildChartData(controller.studentScores);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          NeuContainer(
            color: themeController.backgroundColor,
            width: double.maxFinite,
            borderRadius: BorderRadius.circular(16),
            borderColor: themeController.borderColor,
            borderWidth: 2,
            shadowColor: themeController.borderColor,
            offset: Offset(3, 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_buildChart(examData, context)],
            ),
          ),
        ],
      );
      // return _buildLoadingState();
    });
  }

  Widget _buildLoadingState() {
    return NeuContainer(
      color: themeController.backgroundColor,
      width: double.maxFinite,
      borderRadius: BorderRadius.circular(16),
      borderColor: themeController.borderColor,
      borderWidth: 2,
      shadowColor: themeController.borderColor,
      height: 300,
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 18,
                width: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(8, (index) {
                    return Container(
                      width: 14,
                      height: 80 + (index * 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(8, (index) {
                  return Container(
                    height: 10,
                    width: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final ThemeController themeController = Get.find<ThemeController>();

    return NeuContainer(
      color: themeController.backgroundColor,
      width: double.maxFinite,
      borderRadius: BorderRadius.circular(16),
      borderColor: themeController.borderColor,
      borderWidth: 2,
      shadowColor: themeController.borderColor,
      offset: const Offset(3, 3),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: themeController.borderColor,
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.assessment_outlined,
                size: 40,
                color: themeController.textColorDark,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No exam scores yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: themeController.textColorDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your scores will appear here once you complete a chapter exam.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: themeController.textColorDark.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(
    List<Map<String, dynamic>> examData,
    BuildContext context,
  ) {
    return Container(
      height: 275,
      padding: const EdgeInsets.fromLTRB(0, 50, 10, 10),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.transparent,
              tooltipPadding: const EdgeInsets.all(8),
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final data = examData[group.x.toInt()];
                return BarTooltipItem(
                  '${data['score'].toStringAsFixed(1)}%',
                  TextStyle(fontSize: 10, color: themeController.textColorDark),
                  children: [
                    // TextSpan(
                    //   text: '${data['score'].toStringAsFixed(1)}%',
                    //   style: const TextStyle(
                    //     color: Colors.white70,
                    //     fontSize: 12,
                    //   ),
                    // ),
                  ],
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              axisNameWidget: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 90.0),
                  child: Text(
                    'Chapter Exam',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: themeController.textColorDark,
                    ),
                  ),
                ),
              ),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= examData.length) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      examData[value.toInt()]['label'],
                      style: TextStyle(
                        fontSize: 10,
                        color: themeController.textColorDark,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              axisNameWidget: Text(
                'Test Score',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: themeController.textColorDark,
                ),
              ),
              axisNameSize: 30,

              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                interval: 20,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}',
                    style: TextStyle(
                      fontSize: 10,
                      color: themeController.textColorDark,
                      fontWeight: FontWeight.normal,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 10,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.shade700,
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: examData.asMap().entries.map((entry) {
            final score = entry.value['score'].toDouble();
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: score,
                  color: Colors.green,
                  width: 10,
                  borderRadius: BorderRadius.circular(16),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: 100,
                    color: Colors.transparent,
                  ),
                ),
              ],
              showingTooltipIndicators: [0],
            );
          }).toList(),
        ),
      ),
    );
  }

  double _calculateAverage(List<Map<String, dynamic>> data) {
    if (data.isEmpty) return 0;
    final sum = data.fold<double>(0, (prev, curr) => prev + curr['score']);
    return sum / data.length;
  }

  List<Map<String, dynamic>> buildChartData(List<StudentScoreModel> scores) {
    return scores.map((e) {
      return {
        'label': e.isTermExam
            ? (e.title.contains('Cylinder') ? 'CH' : 'EM')
            : e.chapterNumber.toString(),
        'score': e.score,
      };
    }).toList();
  }
}
