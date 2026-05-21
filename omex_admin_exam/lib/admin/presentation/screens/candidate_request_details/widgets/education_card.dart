import 'package:flutter/material.dart';
import '../../../../../core/constants/color.dart';
import 'common_info_widgets.dart';

class EducationCard extends StatelessWidget {
  final Map<String, dynamic> userData;

  const EducationCard({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final educations = userData['educations'] as List? ?? [];

    return CommonInfoCard(
      title: 'Education Background',
      icon: Icons.school,
      children: educations.isEmpty
          ? [
        Center(
          child: Container(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.school_outlined, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No Education Data Available',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'This candidate has\'t provided any education information yet.',
                  style: TextStyle(color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ]
          : educations.map((education) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.school_outlined, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        education['course'] ?? 'Unknown Course',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[800]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildEducationDetail('Institute', education['institute']),
                _buildEducationDetail('CGPA', education['cgpa']),
                _buildEducationDetail('Year', education['year']),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEducationDetail(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text('$label:', style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'Not specified',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}