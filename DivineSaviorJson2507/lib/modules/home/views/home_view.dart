import 'package:cached_network_image/cached_network_image.dart';
import 'package:divine_savior_2507/model/doctor_list_response.dart';
import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../utils/color_config.dart';
import '../../../widget/widget/custom_loader.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _ProductsMainViewState();
}

class _ProductsMainViewState extends State<HomeView> {
  final HomeViewController controller = Get.find<HomeViewController>();
  final ScrollController categoryScrollController = ScrollController();
  final ScrollController doctorScrollController = ScrollController();
  final FocusNode searchFocusNode = FocusNode();

  bool isSearchAndCategoryVisible = true;
  double lastScrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
  }

  @override
  void dispose() {
    super.dispose();
    searchFocusNode.dispose();
    doctorScrollController.dispose();
  }

  void _setupScrollListener() {
    doctorScrollController.addListener(() {
      final currentPosition = doctorScrollController.position.pixels;

      if (currentPosition <= 10) {
        if (!isSearchAndCategoryVisible) {
          setState(() {
            isSearchAndCategoryVisible = true;
          });
        }
        lastScrollPosition = currentPosition;
        return;
      }

      if (isSearchAndCategoryVisible) {
        setState(() {
          isSearchAndCategoryVisible = false;
        });
      }

      lastScrollPosition = currentPosition;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      color: Colors.grey[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              opacity: isSearchAndCategoryVisible ? 1.0 : 0.0,
              child: isSearchAndCategoryVisible
                  ? Column(
                      children: [
                        AnimatedSlide(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOutCubic,
                          offset: const Offset(0, 0),
                          child: searchBarUI(isLandscape),
                        ),
                        AnimatedSlide(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeInOutCubic,
                          offset: const Offset(0, 0),
                          child: categoryUI(),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          recentDoctorUILatest(),
          Expanded(child: doctorWidget()),
        ],
      ),
    );
  }

  Widget categoryUI() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [categoryWidget()]),
    );
  }

  Widget searchBarUI(isLandscape) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: isLandscape ? 8 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withCustomOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        focusNode: searchFocusNode,
        onChanged: (value) => onSearchTextChanged(value, controller.searchController.text),
        controller: controller.homeSearchController,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey[600]),
        decoration: InputDecoration(
          hintText: "Search doctor's here...",
          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
          suffixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            child: FaIcon(
              FontAwesomeIcons.magnifyingGlass,
              size: 20,
              color: Theme.of(context).primaryColor,
            ),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
        ),
      ),
    );
  }

  final hwCatImage = 80.0;

  Widget recentDoctorUILatest() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 20, 5),
      child: GestureDetector(
        onTap: () {
          setState(() {
            isSearchAndCategoryVisible = !isSearchAndCategoryVisible;
          });
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              PreferenceUtils.getProductTitleLabel(),
              style: const TextStyle(
                color: ColorConfig.black,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),

            AnimatedRotation(
              turns: isSearchAndCategoryVisible ? 0.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: FaIcon(
                FontAwesomeIcons.chevronUp,
                color: ColorConfig.lightPrimaryColor,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onSearchTextChanged(String newText, String value) {
    final query = newText.toLowerCase();
    final trimmed = value.replaceFirst(RegExp(r'^\s+'), '');

    controller.doctorList.assignAll(
      controller.allDoctorList.where((doctor) {
        final name = doctor.text.toLowerCase();
        final address = doctor.doctorAddress.toLowerCase();
        final username = doctor.username.toLowerCase();
        return name.contains(query) || address.contains(query) || username.contains(query);
      }),
    );

    if (value != trimmed) {
      controller.searchController.text = trimmed;
      controller.searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: trimmed.length),
      );
    }
  }

  Widget categoryWidget() {
    return Obx(() {
      if (controller.isCategoryLoading.value) {
        return Container(
          height: 125,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withCustomOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(child: CircularProgressIndicator()),
        );
      } else if (controller.categoryList.isEmpty) {
        return Container(
          height: 125,
          decoration: BoxDecoration(
            color: ColorConfig.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
          ),
          child: const Center(
            child: Text(
              'No categories available.',
              style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        );
      } else {
        return SizedBox(
          height: 125,
          child: ListView.builder(
            controller: categoryScrollController,
            scrollDirection: Axis.horizontal,
            itemCount: controller.categoryList.length,
            itemBuilder: (context, index) {
              final product = controller.categoryList[index];
              return Obx(() {
                final isSelected = controller.selectedCategoryIDHome.value == product.value;
                return GestureDetector(
                  onTap: () {
                    controller.homeSearchController.clear();
                    controller.filterDoctorListByCategory(product.value, product.name);
                  },
                  child: Container(
                    width: 125,
                    margin: const EdgeInsets.only(right: 10.0),
                    decoration: BoxDecoration(
                      color: isSelected ? ColorConfig.lightestPrimaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? ColorConfig.lightPrimaryColor.withCustomOpacity(0.2)
                                  : Colors.grey[50],
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: product.image.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: product.image,
                                      height: hwCatImage,
                                      width: hwCatImage,
                                      fit: BoxFit.contain,
                                      errorWidget: (context, url, error) => Center(
                                        child: Image.asset(
                                          "assets/images/ic_pharma.png",
                                          height: hwCatImage,
                                          width: hwCatImage,
                                        ),
                                      ),
                                      placeholder: (ctx, url) => const Center(
                                        child: SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CustomLoader(),
                                        ),
                                      ),
                                    )
                                  : Image.asset(
                                      "assets/images/ic_pharma.png",
                                      height: hwCatImage,
                                      width: hwCatImage,
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Flexible(
                            child: Text(
                              product.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: isSelected ? ColorConfig.lightPrimaryColor : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        );
      }
    });
  }

  Widget doctorWidget() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Obx(() {
        final doctorList = controller.doctorList;

        return controller.isLoading.value && doctorList.isEmpty
            ? Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withCustomOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()),
                ),
              )
            : doctorList.isEmpty
            ? Container(
                margin: const EdgeInsets.fromLTRB(0, 0, 0, 16),
                decoration: BoxDecoration(
                  color: ColorConfig.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200, width: 1.5),
                ),
                child: const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text(
                      'No doctor available.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              )
            : ListView.builder(
                controller: doctorScrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: doctorList.length,
                itemBuilder: (context, index) {
                  if (index == doctorList.length) {
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withCustomOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }
                  final doctor = doctorList[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 9.0),
                    decoration: BoxDecoration(
                      color: ColorConfig.white,
                      border: Border.all(color: Colors.grey.shade200, width: 1.5),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.0),
                        onTap: () {
                          searchFocusNode.unfocus();
                          Get.toNamed(AppRoutes.fullScreenProductView, arguments: doctor);
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.text,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 17,
                                        color: Colors.black,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    if (doctor.doctorAddress.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                color: Colors.grey.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Center(
                                                child: FaIcon(
                                                  FontAwesomeIcons.locationDot,
                                                  size: 14,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                doctor.doctorAddress,
                                                style: TextStyle(
                                                  color: Colors.grey[700],
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                  height: 1.3,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: const FaIcon(
                                              FontAwesomeIcons.solidUser,
                                              size: 14,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            "Created by ${doctor.username}",
                                            style: TextStyle(
                                              color: Colors.grey[700],
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                children: [
                                  const SizedBox(height: 2),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.green.withCustomOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.green.withCustomOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () {
                                          Get.toNamed(AppRoutes.editDoctor, arguments: doctor);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: FaIcon(
                                            FontAwesomeIcons.penToSquare,
                                            color: Colors.green[700],
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red.withCustomOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.red.withCustomOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () {
                                          _showDeleteConfirmation(context, doctor);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: FaIcon(
                                            FontAwesomeIcons.trashCan,
                                            color: Colors.red[700],
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
      }),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Doctor doctor) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withCustomOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withCustomOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_outline, size: 32, color: Colors.red),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Confirm Deletion",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Are you sure you want to delete ${doctor.text}?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withCustomOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.deleteAPIData(context, doctor.id);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            "Delete",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
