import 'package:flutter/material.dart';

import '../../../../../core/constants/color.dart';
import '../controller/candidate_history_controller.dart';
import 'section_container_widget.dart';

class EducationBackgroundWidget extends StatelessWidget {
  final Map<String, dynamic> userDetails;
  final CandidateHistoryController controller;

  const EducationBackgroundWidget({super.key, required this.userDetails, required this.controller});

  @override
  Widget build(BuildContext context) {
    final educations = userDetails['educations'] as List?;

    return SectionContainer(
      icon: Icons.book,
      title: 'Education background',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            if (educations != null && educations.isNotEmpty)
              ...educations.map((e) => _buildEduItem(e as Map<String, dynamic>))
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No Education Data Available', style: TextStyle(color: Colors.grey)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEduItem(Map<String, dynamic> edu) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.school_outlined, color: primaryColor, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(edu['course'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[800])),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => controller.launchMaps(edu['institute']),
          child: _detailRow('Institute', edu['institute']),
        ),
        _detailRow('CGPA', edu['cgpa']),
        _detailRow('Year', edu['year']),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text('$label:', style: TextStyle(color: Colors.grey[600]))),
          Expanded(child: Text(value?.toString() ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}