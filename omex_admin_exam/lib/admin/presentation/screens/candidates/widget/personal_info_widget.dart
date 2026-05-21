import 'package:flutter/material.dart';

import '../controller/candidate_history_controller.dart';
import 'section_container_widget.dart';

class PersonalInfoWidget extends StatelessWidget {
  final Map<String, dynamic> userDetails;
  final CandidateHistoryController controller;

  const PersonalInfoWidget({super.key, required this.userDetails, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      icon: Icons.person,
      title: 'Personal Information',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  infoRow(Icons.person, 'Name', userDetails['name'] ?? ''),
                  infoRow(Icons.email, 'Email', userDetails['email'] ?? '', onTap: () => controller.openMail(userDetails['email'])),
                  infoRow(Icons.phone, 'Mobile', userDetails['mobile'] ?? ''),
                  infoRow(Icons.location_on, 'Address', userDetails['address'] ?? '', onTap: () => controller.launchMaps(userDetails['address'])),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  infoRow(Icons.verified_user, 'Status', userDetails['verification_status'] ?? ''),
                  infoRow(Icons.cake, 'Date of Birth', userDetails['dob'] ?? ''),
                  infoRow(Icons.wc_rounded, 'Gender', userDetails['gender'] ?? ''),
                  infoRow(Icons.access_time_filled, 'Registered On', userDetails['created_at'] ?? ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}