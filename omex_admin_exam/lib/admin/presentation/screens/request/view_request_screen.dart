import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:omex_admin_exam/admin/routes/admin_route.dart';
import 'package:omex_admin_exam/core/common/utils.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../controller/data_mode_controller.dart';
import 'controller/candidate_request_controller.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final CandidateRequestController controller = Get.put(
    CandidateRequestController(),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            viewRequestText,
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
                      controller.dataModeAdminPanelController.isUserMode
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
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream:
          controller.viewRequest.orderBy('created_at', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return shimmerLoading();
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Please try again later',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'assets/animation/no_user.json',
                        height: 400,
                        width: 400,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No requests found',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                          color: Colors.red[700],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Requests will appear here when available',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 17, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = snapshot.data!.docs;
            final filteredData =
                data.where((doc) {
                  final userData = doc.data() as Map<String, dynamic>;
                  return userData['verification_status'] != 'approved';
                }).toList();

            if (filteredData.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'assets/animation/no_user.json',
                        height: 400,
                        width: 400,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No requests found',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                          color: Colors.red[700],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'All requests are either approved or have been processed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 17, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: ListView.separated(
                padding: EdgeInsets.all(16),
                itemCount: filteredData.length,
                separatorBuilder: (context, index) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = filteredData[index];
                  final userData = doc.data() as Map<String, dynamic>;
                  final name = userData['name'] ?? 'Unknown';
                  final mobile = userData['mobile'] ?? 'N/A';
                  final language = userData['language'] ?? 'N/A';
                  final experienceLevel = userData['experience_level'] ?? 'N/A';
                  final totalExperience = userData['total_experience'] ?? 'N/A';
                  final status = userData['verification_status'] ?? 'unknown';

                  return Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(10),
                    shadowColor: Colors.black.withValues(alpha: 0.1),
                    child: InkWell(
                      onTap:
                          () => Get.toNamed(
                            AdminAppRoutes.allInformationScreen,
                            arguments: {
                              'userData': userData,
                              'userId': doc.id,
                              'docId': doc.id,
                            },
                          ),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(30),
                                    child: Icon(Icons.person_2_sharp),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: Colors.black87,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 6),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Utils.getStatusColor(
                                            status,
                                          ).withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Utils.getStatusColor(
                                              status,
                                            ).withValues(alpha: 0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          getStatusText(status),
                                          style: TextStyle(
                                            color: Utils.getStatusColor(status),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    onPressed:
                                        () => controller.showDeleteConfirmation(
                                          context,
                                          doc.id,
                                          name,
                                        ),
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: Colors.red[600],
                                      size: 22,
                                    ),
                                    tooltip: 'Delete Request',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                children: [
                                  infoRow(Icons.phone, 'Mobile', mobile),
                                  SizedBox(height: 12),
                                  infoRow(Icons.language, 'Language', language),
                                  SizedBox(height: 12),
                                  infoRow(
                                    Icons.trending_up,
                                    'Experience Level',
                                    experienceLevel,
                                  ),
                                  SizedBox(height: 12),
                                  infoRow(
                                    Icons.work_history,
                                    'Total Experience',
                                    totalExperience,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget shimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: EdgeInsets.only(bottom: 16),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 20,
                            color: Colors.white,
                          ),
                          SizedBox(height: 10),
                          Container(
                            width: 100,
                            height: 20,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      shimmerInfoRow(),
                      SizedBox(height: 12),
                      shimmerInfoRow(),
                      SizedBox(height: 12),
                      shimmerInfoRow(),
                      SizedBox(height: 12),
                      shimmerInfoRow(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget shimmerInfoRow() {
    return Row(
      children: [
        Container(width: 18, height: 18, color: Colors.white),
        SizedBox(width: 12),
        Container(width: 100, height: 16, color: Colors.white),
        Expanded(child: Container(height: 16, color: Colors.white)),
      ],
    );
  }

  String getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'in_exam':
        return 'In Exam';
      case 'in_review':
        return 'In Review';
      case 'complete':
        return 'Complete';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  Widget infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        SizedBox(width: 12),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 14, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
