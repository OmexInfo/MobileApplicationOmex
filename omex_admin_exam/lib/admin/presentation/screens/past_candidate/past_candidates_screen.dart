import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:omex_admin_exam/core/utils/custom_snackbar.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/common/utils.dart';
import '../../../../core/constants/color.dart';
import '../../../../core/constants/strings.dart';
import '../../../controller/data_mode_controller.dart';
import '../candidates/candidate_screen.dart';

class PastCandidateScreen extends StatefulWidget {
  const PastCandidateScreen({super.key});

  @override
  State<PastCandidateScreen> createState() => _PastCandidateScreenState();
}

class _PastCandidateScreenState extends State<PastCandidateScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );

  String _searchQuery = '';
  String _selectedStatus = 'all';
  String _selectedExperienceLevel = 'all';
  String _selectedLanguage = 'all';
  String _selectedApprovedBy = 'all';
  String _selectedReviewedBy = 'all';
  DateTimeRange? _selectedDateRange;
  bool _showFilters = false;
  late AnimationController _filterAnimationController;
  late Animation<double> _filterAnimation;
  Set<String> _availableStatuses = {'all'};
  Set<String> _availableExperienceLevels = {'all'};
  Set<String> _availableLanguages = {'all'};
  Set<String> _availableTotalExperiences = {'all'};
  Set<String> _availableApprovedBy = {'all'};
  Set<String> _availableReviewedBy = {'all'};

  @override
  void initState() {
    super.initState();
    _filterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _filterAnimation = CurvedAnimation(
      parent: _filterAnimationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _filterAnimationController.dispose();
    super.dispose();
  }

  void _toggleFilters() {
    setState(() {
      _showFilters = !_showFilters;
      if (_showFilters) {
        _filterAnimationController.forward();
      } else {
        _filterAnimationController.reverse();
      }
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedStatus = 'all';
      _selectedExperienceLevel = 'all';
      _selectedLanguage = 'all';
      _selectedApprovedBy = 'all';
      _selectedReviewedBy = 'all';
      _selectedDateRange = null;
    });
  }

  void _extractFilterOptions(List<DocumentSnapshot> documents) {
    _availableStatuses = {'all'};
    _availableExperienceLevels = {'all'};
    _availableLanguages = {'all'};
    _availableTotalExperiences = {'all'};
    _availableApprovedBy = {'all'};
    _availableReviewedBy = {'all'};

    for (var doc in documents) {
      final data = doc.data() as Map<String, dynamic>;

      if (data['verification_status'] != null &&
          data['verification_status'].toString().trim().isNotEmpty) {
        _availableStatuses.add(data['verification_status'].toString());
      }

      if (data['experience_level'] != null &&
          data['experience_level'].toString().trim().isNotEmpty) {
        _availableExperienceLevels.add(data['experience_level'].toString());
      }

      if (data['language'] != null &&
          data['language'].toString().trim().isNotEmpty) {
        _availableLanguages.add(data['language'].toString());
      }

      if (data['total_experience'] != null &&
          data['total_experience'].toString().trim().isNotEmpty) {
        _availableTotalExperiences.add(data['total_experience'].toString());
      }

      if (data['approved_by'] != null &&
          data['approved_by'].toString().trim().isNotEmpty) {
        _availableApprovedBy.add(data['approved_by'].toString());
      }

      if (data['application_review_by'] != null &&
          data['application_review_by'].toString().trim().isNotEmpty) {
        _availableReviewedBy.add(data['application_review_by'].toString());
      }
    }
  }

  bool _matchesFilters(Map<String, dynamic> doc) {
    if (_searchQuery.isNotEmpty) {
      final searchLower = _searchQuery.toLowerCase();
      final name = (doc['name'] ?? '').toString().toLowerCase();
      final mobile = (doc['mobile'] ?? '').toString().toLowerCase();
      final email = (doc['email'] ?? '').toString().toLowerCase();

      if (!name.contains(searchLower) &&
          !mobile.contains(searchLower) &&
          !email.contains(searchLower)) {
        return false;
      }
    }

    if (_selectedStatus != 'all') {
      if ((doc['verification_status'] ?? '').toString() != _selectedStatus) {
        return false;
      }
    }

    if (_selectedExperienceLevel != 'all') {
      if ((doc['experience_level'] ?? '').toString() !=
          _selectedExperienceLevel) {
        return false;
      }
    }

    if (_selectedLanguage != 'all') {
      if ((doc['language'] ?? '').toString() != _selectedLanguage) {
        return false;
      }
    }

    if (_selectedApprovedBy != 'all') {
      if ((doc['approved_by'] ?? '').toString() != _selectedApprovedBy) {
        return false;
      }
    }

    if (_selectedReviewedBy != 'all') {
      if ((doc['application_review_by'] ?? '').toString() !=
          _selectedReviewedBy) {
        return false;
      }
    }

    if (_selectedDateRange != null && doc['exam_start_time'] != null) {
      final examDate = (doc['exam_start_time'] as Timestamp).toDate();
      if (examDate.isBefore(_selectedDateRange!.start) ||
          examDate.isAfter(
            _selectedDateRange!.end.add(const Duration(days: 1)),
          )) {
        return false;
      }
    }

    return true;
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildDropdownFilter({
    required String label,
    required IconData icon,
    required String value,
    required Set<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final sortedOptions =
        options.toList()..sort((a, b) {
          if (a == 'all') return -1;
          if (b == 'all') return 1;
          return a.compareTo(b);
        });
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: Colors.red[600]),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: primaryColor),
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                underline: const SizedBox(),
                onChanged: onChanged,
                items:
                    sortedOptions.map((option) {
                      return DropdownMenuItem(
                        value: option,
                        child: Text(
                          option == 'all' ? 'All' : option,
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                option == 'all'
                                    ? Colors.grey[600]
                                    : Colors.black87,
                            fontWeight:
                                option == 'all'
                                    ? FontWeight.w400
                                    : FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _searchQuery.isNotEmpty ||
        _selectedStatus != 'all' ||
        _selectedExperienceLevel != 'all' ||
        _selectedLanguage != 'all' ||
        _selectedApprovedBy != 'all' ||
        _selectedReviewedBy != 'all' ||
        _selectedDateRange != null;
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6, // Number of shimmer items to show
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              height: 20,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: 100,
                              height: 15,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _buildShimmerInfoRow(),
                      const SizedBox(height: 12),
                      _buildShimmerInfoRow(),
                      const SizedBox(height: 12),
                      _buildShimmerInfoRow(),
                      const SizedBox(height: 12),
                      _buildShimmerInfoRow(),
                      const SizedBox(height: 12),
                      _buildShimmerInfoRow(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerInfoRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 18, height: 18, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: Container(height: 14, color: Colors.white)),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: Container(height: 14, color: Colors.white)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            '$label:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            pastCompleteText,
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
                      dataModeAdminPanelController.isAdminMode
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
            Stack(
              children: [
                IconButton(
                  onPressed: _toggleFilters,
                  icon: Icon(
                    _showFilters ? Icons.filter_list_off : Icons.filter_list,
                  ),
                  tooltip: 'Toggle Filters',
                ),
                if (_hasActiveFilters())
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            if (_hasActiveFilters())
              IconButton(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_sharp),
                tooltip: 'Clear Filters',
              ),
          ],
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by name, mobile, or email...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon:
                      _searchQuery.isNotEmpty
                          ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear, color: Colors.grey),
                          )
                          : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.red),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _filterAnimation,
              builder: (context, child) {
                return SizeTransition(
                  sizeFactor: _filterAnimation,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[200]!),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Filters',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            if (_hasActiveFilters())
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Active',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.red[600],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDropdownFilter(
                          label: 'Status',
                          icon: Icons.check_circle_outline,
                          value: _selectedStatus,
                          options: _availableStatuses,
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
                            });
                          },
                        ),
                        _buildDropdownFilter(
                          label: 'Experience',
                          icon: Icons.trending_up,
                          value: _selectedExperienceLevel,
                          options: _availableExperienceLevels,
                          onChanged: (value) {
                            setState(() {
                              _selectedExperienceLevel = value!;
                            });
                          },
                        ),
                        _buildDropdownFilter(
                          label: 'Language',
                          icon: Icons.code,
                          value: _selectedLanguage,
                          options: _availableLanguages,
                          onChanged: (value) {
                            setState(() {
                              _selectedLanguage = value!;
                            });
                          },
                        ),
                        _buildDropdownFilter(
                          label: 'Approved By',
                          icon: Icons.person_outline,
                          value: _selectedApprovedBy,
                          options: _availableApprovedBy,
                          onChanged: (value) {
                            setState(() {
                              _selectedApprovedBy = value!;
                            });
                          },
                        ),
                        _buildDropdownFilter(
                          label: 'Reviewed By',
                          icon: Icons.verified_user,
                          value: _selectedReviewedBy,
                          options: _availableReviewedBy,
                          onChanged: (value) {
                            setState(() {
                              _selectedReviewedBy = value!;
                            });
                          },
                        ),
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.date_range,
                                  size: 20,
                                  color: Colors.red[600],
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Date Range',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 3,
                                child: GestureDetector(
                                  onTap: () async {
                                    final DateTimeRange? picked =
                                        await showDateRangePicker(
                                          context: context,
                                          firstDate: DateTime(2020),
                                          lastDate: DateTime.now(),
                                          initialDateRange: _selectedDateRange,
                                          builder: (context, child) {
                                            return Theme(
                                              data: Theme.of(context).copyWith(
                                                colorScheme:
                                                    ColorScheme.fromSeed(
                                                      seedColor: Colors.red,
                                                    ),
                                              ),
                                              child: child!,
                                            );
                                          },
                                        );
                                    if (picked != null) {
                                      setState(() {
                                        _selectedDateRange = picked;
                                      });
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: primaryColor),
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _selectedDateRange == null
                                                ? 'Select date range'
                                                : '${DateFormat('MMM dd').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color:
                                                  _selectedDateRange == null
                                                      ? Colors.grey[600]
                                                      : Colors.black87,
                                              fontWeight:
                                                  _selectedDateRange == null
                                                      ? FontWeight.w400
                                                      : FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          _selectedDateRange != null
                                              ? Icons.clear
                                              : Icons.calendar_today,
                                          size: 18,
                                          color: Colors.grey[600],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedDateRange != null)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                const SizedBox(width: 44),
                                TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _selectedDateRange = null;
                                    });
                                  },
                                  icon: const Icon(Icons.clear, size: 16),
                                  label: const Text('Clear Date Range'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance
                        .collection(
                          dataModeAdminPanelController.mainUserRootName,
                        )
                        .doc('interviewer')
                        .collection('registration')
                        .orderBy('exam_start_time', descending: true)
                        .snapshots(),
                builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildShimmerLoading();
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${snapshot.error}',
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {});
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Lottie.asset(
                            'assets/animation/no_user.json',
                            height: 400,
                            width: 400,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No candidates found',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add candidates to see them here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final allDocs = snapshot.data!.docs;
                  _extractFilterOptions(allDocs);
                  final filteredDocs =
                      allDocs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return _matchesFilters(data);
                      }).toList();

                  if (filteredDocs.isEmpty && _hasActiveFilters()) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No results found',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your filters or search terms.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _clearFilters,
                            child: const Text('Clear All Filters'),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      if (_hasActiveFilters())
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: Colors.red[50],
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.red[600],
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Showing ${filteredDocs.length} of ${allDocs.length} candidates',
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            final doc =
                                filteredDocs[index].data()
                                    as Map<String, dynamic>;
                            final status =
                                doc['verification_status'] ?? 'pending';

                            return GestureDetector(
                              onTap: () {
                                if (status == 'approved') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => CandidateHistoryScreen(
                                            interviewerData: doc,
                                            userId: filteredDocs[index].id,
                                          ),
                                    ),
                                  );
                                } else {
                                  SnackbarUtil.show(
                                    title: "Warning",
                                    message:
                                        "Only basic user information is available. Please complete the examination before proceeding.",
                                    backgroundColor: Colors.amber,
                                  );
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 60,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.red[400]!,
                                                  Colors.red[600]!,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: 30,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  doc['name'] ?? 'N/A',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 18,
                                                    color: Colors.black87,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 6),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Utils.getStatusColor(
                                                      status,
                                                    ).withValues(alpha: 0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        _getStatusIcon(status),
                                                        size: 14,
                                                        color:
                                                            Utils.getStatusColor(
                                                              status,
                                                            ),
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        status.toUpperCase(),
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              Utils.getStatusColor(
                                                                status,
                                                              ),
                                                        ),
                                                      ),
                                                    ],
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
                                              onPressed: () async {
                                                final confirmDelete = await showDialog<
                                                  bool
                                                >(
                                                  context: context,
                                                  builder: (
                                                    BuildContext context,
                                                  ) {
                                                    return AlertDialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              10,
                                                            ),
                                                      ),
                                                      title: Row(
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .warning_amber_rounded,
                                                            color:
                                                                Colors.orange,
                                                            size: 28,
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          Text(
                                                            'Confirm Delete',
                                                            style: TextStyle(
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      content: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            'Are you sure you want to delete this candidate\'s record?',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 12,
                                                          ),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  12,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  Colors
                                                                      .grey
                                                                      .shade100,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                              border: Border.all(
                                                                color:
                                                                    Colors
                                                                        .grey
                                                                        .shade300,
                                                              ),
                                                            ),
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .person_outline,
                                                                  color:
                                                                      Colors
                                                                          .grey
                                                                          .shade600,
                                                                ),
                                                                const SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    doc['name'] ??
                                                                        'Unknown Candidate',
                                                                    style: TextStyle(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      fontSize:
                                                                          15,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                        ],
                                                      ),
                                                      actionsPadding:
                                                          const EdgeInsets.fromLTRB(
                                                            24,
                                                            0,
                                                            24,
                                                            20,
                                                          ),
                                                      actions: <Widget>[
                                                        ElevatedButton(
                                                          onPressed:
                                                              () => Get.back(),
                                                          style: TextButton.styleFrom(
                                                            elevation: 0,
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      24,
                                                                  vertical: 12,
                                                                ),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                              side: BorderSide(
                                                                color:
                                                                    Colors.grey,
                                                                width: 1,
                                                              ),
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .cancel_outlined,
                                                                color:
                                                                    Colors
                                                                        .grey
                                                                        .shade700,
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              Text(
                                                                'Cancel',
                                                                style: TextStyle(
                                                                  color:
                                                                      Colors
                                                                          .grey
                                                                          .shade700,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        ElevatedButton(
                                                          onPressed:
                                                              () =>
                                                                  Navigator.of(
                                                                    context,
                                                                  ).pop(true),
                                                          style: ElevatedButton.styleFrom(
                                                            backgroundColor:
                                                                Colors.red,
                                                            foregroundColor:
                                                                Colors.white,
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      24,
                                                                  vertical: 12,
                                                                ),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    10,
                                                                  ),
                                                            ),
                                                            elevation: 0,
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              const Icon(
                                                                Icons
                                                                    .delete_outline,
                                                                size: 18,
                                                              ),
                                                              const SizedBox(
                                                                width: 6,
                                                              ),
                                                              const Text(
                                                                'Delete',
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                                if (confirmDelete == true) {
                                                  try {
                                                    await FirebaseFirestore
                                                        .instance
                                                        .collection(
                                                          dataModeAdminPanelController
                                                              .mainUserRootName,
                                                        )
                                                        .doc('interviewer')
                                                        .collection(
                                                          'registration',
                                                        )
                                                        .doc(
                                                          filteredDocs[index]
                                                              .id,
                                                        )
                                                        .delete();
                                                  } catch (e) {
                                                    print(
                                                      'Error deleting document: $e',
                                                    );
                                                  }
                                                }
                                              },
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Colors.red[600],
                                                size: 22,
                                              ),
                                              tooltip: 'Delete Record',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.all(20),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50],
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        children: [
                                          _buildInfoRow(
                                            Icons.phone,
                                            'Mobile',
                                            doc['mobile'] ?? 'N/A',
                                          ),
                                          const SizedBox(height: 12),
                                          _buildInfoRow(
                                            Icons.language,
                                            'Language',
                                            doc['language'] ?? 'N/A',
                                          ),
                                          const SizedBox(height: 12),
                                          _buildInfoRow(
                                            Icons.trending_up,
                                            'Experience Level',
                                            doc['experience_level'] ?? 'N/A',
                                          ),
                                          const SizedBox(height: 12),
                                          _buildInfoRow(
                                            Icons.work_history,
                                            'Total Experience',
                                            doc['total_experience'] ?? 'N/A',
                                          ),
                                          if (doc['exam_start_time'] !=
                                              null) ...[
                                            const SizedBox(height: 12),
                                            _buildInfoRow(
                                              Icons.play_circle_outline,
                                              'Exam Start Time',
                                              DateFormat(
                                                'MMM dd, yyyy hh:mm a',
                                              ).format(
                                                (doc['exam_start_time']
                                                        as Timestamp)
                                                    .toDate(),
                                              ),
                                            ),
                                          ],
                                          if (doc['exam_finish_time'] !=
                                              null) ...[
                                            const SizedBox(height: 12),
                                            _buildInfoRow(
                                              Icons.stop_circle_outlined,
                                              'Exam Complete Time',
                                              DateFormat(
                                                'MMM dd, yyyy hh:mm a',
                                              ).format(
                                                (doc['exam_finish_time']
                                                        as Timestamp)
                                                    .toDate(),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 12),
                                          _buildInfoRow(
                                            Icons.person_outline,
                                            'Questions Checked By',
                                            doc['approved_by'] ?? 'N/A',
                                          ),
                                          const SizedBox(height: 12),
                                          _buildInfoRow(
                                            Icons.verified_user,
                                            'Interview Approved By',
                                            doc['application_review_by'] ??
                                                'N/A',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
