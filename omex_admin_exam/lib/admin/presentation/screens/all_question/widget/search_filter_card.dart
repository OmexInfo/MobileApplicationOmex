import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../controller/all_question_controller.dart';

class SearchAndFilterCard extends StatelessWidget {
  final AllQuestionController controller;
  final bool isTablet;

  const SearchAndFilterCard({
    super.key,
    required this.controller,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: isTablet ? 20 : 16),
            _buildSearchBar(),
            SizedBox(height: isTablet ? 16 : 12),
            _buildFilterToggle(),
            AnimatedBuilder(
              animation: controller.filterAnimation,
              builder: (context, child) {
                return ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: controller.filterAnimation.value,
                    child: child,
                  ),
                );
              },
              child: _buildFilterSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.search, color: Colors.red, size: isTablet ? 28 : 24),
        SizedBox(width: isTablet ? 12 : 8),
        Text(
          "Search & Filter Questions",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTablet ? 20 : 16,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextFormField(
      style: TextStyle(fontSize: isTablet ? 18 : 16),

      // ADD THIS: Connect the controller
      controller: controller.searchController,

      // REMOVE THIS: initialValue cannot be used with a controller
      // initialValue: controller.searchText.value,
      decoration: InputDecoration(
        hintText: "Search questions...",
        hintStyle: TextStyle(fontSize: isTablet ? 16 : 14),
        prefixIcon: Icon(
          Icons.search,
          color: Colors.red,
          size: isTablet ? 28 : 24,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.red.shade50,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 20 : 16,
        ),

        // OPTIONAL: Add a clear button icon inside the search bar for better UX
        suffixIcon: Obx(
          () =>
              controller.searchText.value.isNotEmpty
                  ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      controller.searchController.clear();
                      controller.searchText.value = '';
                    },
                  )
                  : const SizedBox.shrink(),
        ),
      ),
      onChanged: (value) => controller.searchText.value = value,
    );
  }

  Widget _buildFilterToggle() {
    return InkWell(
      onTap: controller.toggleFilters,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 16 : 12,
          vertical: isTablet ? 16 : 12,
        ),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: Colors.red, size: isTablet ? 24 : 20),
                SizedBox(width: isTablet ? 12 : 8),
                Text(
                  'Advanced Filters',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 16 : 14,
                  ),
                ),
                SizedBox(width: isTablet ? 12 : 8),
                Obx(
                  () =>
                      controller.hasActiveFilters
                          ? _buildFilterBadge()
                          : const SizedBox.shrink(),
                ),
              ],
            ),
            GetBuilder<AllQuestionController>(
              id: 'filter_icon',
              builder:
                  (_) => AnimatedRotation(
                    turns: controller.isFilterExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.red,
                      size: isTablet ? 24 : 20,
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBadge() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 10 : 8,
        vertical: isTablet ? 4 : 2,
      ),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        controller.activeFilterCount.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: isTablet ? 14 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Padding(
      padding: EdgeInsets.only(top: isTablet ? 20 : 16),
      child: Obx(
        () => Column(
          children: [
            if (isTablet)
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      hint: "Programming Language",
                      value: controller.selectedLanguage.value,
                      items: controller.languagesList,
                      onChanged:
                          (val) => controller.selectedLanguage.value = val,
                      icon: Icons.code,
                    ),
                  ),
                  SizedBox(width: isTablet ? 16 : 12),
                  Expanded(
                    child: _buildDropdown(
                      hint: "Experience Level",
                      value: controller.selectedLevel.value,
                      items: controller.levelsList,
                      onChanged: (val) => controller.selectedLevel.value = val,
                      icon: Icons.bar_chart,
                    ),
                  ),
                ],
              )
            else ...[
              _buildDropdown(
                hint: "Programming Language",
                value: controller.selectedLanguage.value,
                items: controller.languagesList,
                onChanged: (val) => controller.selectedLanguage.value = val,
                icon: Icons.code,
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                hint: "Experience Level",
                value: controller.selectedLevel.value,
                items: controller.levelsList,
                onChanged: (val) => controller.selectedLevel.value = val,
                icon: Icons.bar_chart,
              ),
            ],
            SizedBox(height: isTablet ? 16 : 12),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown(
                    hint: "Question Type",
                    value: controller.selectedType.value,
                    items: controller.questionTypes,
                    onChanged: (val) => controller.selectedType.value = val,
                    icon: Icons.quiz,
                  ),
                ),
                SizedBox(width: isTablet ? 16 : 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.clear_all,
                      color: Colors.red,
                      size: isTablet ? 24 : 20,
                    ),
                    tooltip: "Clear all filters",
                    onPressed: controller.clearAllFilters,
                    padding: EdgeInsets.all(isTablet ? 16 : 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required IconData icon,
  }) {
    if (controller.isLoading.value) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: isTablet ? 60 : 50,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          ),
        ),
      );
    }
    return DropdownButtonFormField<String>(
      value: value,
      hint: Row(
        children: [
          Icon(icon, size: isTablet ? 20 : 18, color: Colors.red),
          SizedBox(width: isTablet ? 12 : 8),
          Expanded(
            child: Text(
              hint,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: isTablet ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
      isExpanded: true,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isTablet ? 12 : 10),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.red.shade50,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isTablet ? 20 : 16,
          vertical: isTablet ? 20 : 16,
        ),
      ),
      items:
          items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(fontSize: isTablet ? 16 : 14),
                  ),
                ),
              )
              .toList(),
      onChanged: onChanged,
    );
  }
}
