import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'section_container_widget.dart';

class OtherInfoWidget extends StatelessWidget {
  final Map<String, dynamic> userDetails;

  const OtherInfoWidget({super.key, required this.userDetails});

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'Not Provided';
    if (timestamp is Timestamp) {
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(timestamp.toDate());
    }
    return timestamp.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      icon: Icons.info_outline,
      title: 'Other Information',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  infoRow(Icons.timer_rounded, 'Exam Start', _formatDate(userDetails['exam_start_time'])),
                  infoRow(Icons.person_search_rounded, 'Review By', userDetails['application_review_by'] ?? ''),
                  infoRow(Icons.verified_user, 'Answer Check By', userDetails['approved_by'] ?? ''),
                  infoRow(Icons.vpn_key, 'Secret Key', userDetails['secret_key'] ?? ''),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  infoRow(Icons.timer_off, 'Exam Finish', _formatDate(userDetails['exam_finish_time'])),
                  infoRow(Icons.access_time_filled_outlined, 'Review Time', _formatDate(userDetails['application_review_timestamp'])),
                  infoRow(Icons.verified_user, 'Answer Check Time', _formatDate(userDetails['approved_timestamp'])),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}