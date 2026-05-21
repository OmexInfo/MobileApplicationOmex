import 'package:flutter/material.dart';

import 'section_container_widget.dart';

class ProfessionalInfoWidget extends StatelessWidget {
  final Map<String, dynamic> userDetails;

  const ProfessionalInfoWidget({super.key, required this.userDetails});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      icon: Icons.business_center,
      title: 'Professional Information',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            infoRow(Icons.code, 'Programming Language', userDetails['language'] ?? ''),
            infoRow(Icons.bar_chart_outlined, 'Experience Level', userDetails['experience_level'] ?? ''),
            infoRow(Icons.timeline, 'Total Experience', userDetails['total_experience'] ?? ''),
          ],
        ),
      ),
    );
  }
}