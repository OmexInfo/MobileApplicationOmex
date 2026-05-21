import 'package:flutter/material.dart';
import 'common_info_widgets.dart';

class ProfessionalInfoCard extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfessionalInfoCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return CommonInfoCard(
      title: 'Professional Information',
      icon: Icons.work,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            children: [
              InfoRowWidget(icon: Icons.code, label: 'Programming Language', value: userData['language']),
              InfoRowWidget(icon: Icons.trending_up, label: 'Experience Level', value: userData['experience_level']),
              InfoRowWidget(icon: Icons.schedule, label: 'Total Experience', value: userData['total_experience']),
            ],
          ),
        ),
      ],
    );
  }
}