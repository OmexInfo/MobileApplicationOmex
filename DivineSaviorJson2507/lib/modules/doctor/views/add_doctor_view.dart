import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

import '../../../utils/color_config.dart';
import '../../../widget/widget/custom_network_image.dart';
import '../../../widget/widget/custom_snackbar.dart';

class AddDoctorView extends StatefulWidget {
  const AddDoctorView({super.key});

  @override
  State<AddDoctorView> createState() => _AddDoctorViewState();
}

class _AddDoctorViewState extends State<AddDoctorView> {
  final HomeViewController controller = Get.find<HomeViewController>();
  TextEditingController addressController = TextEditingController();
  final ScrollController categoryScrollController = ScrollController();
  final ScrollController doctorScrollController = ScrollController();
  final FocusNode searchFocusNode = FocusNode();

  bool isSearchAndCategoryVisible = true;
  double lastScrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    setupScrollListener();
  }

  @override
  void dispose() {
    super.dispose();
    searchFocusNode.dispose();
    doctorScrollController.dispose();
  }

  void setupScrollListener() {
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
    return Column(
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
                ? AnimatedSlide(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOutCubic,
                    offset: const Offset(0, 0),
                    child: doctorDetailsSection(context, isLandscape),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        categoryUI(isLandscape),
        Expanded(child: productList()),
      ],
    );
  }

  Widget doctorDetailsSection(BuildContext context, bool isLandscape) {
    return Obx(() {
      return Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            height: controller.isDoctorDetailsExpanded.value ? null : 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: controller.isDoctorDetailsExpanded.value ? 1.0 : 0.0,
              child: controller.isDoctorDetailsExpanded.value
                  ? Container(
                      margin: EdgeInsets.fromLTRB(16, isLandscape ? 8 : 16, 16, 0),
                      child: isLandscape
                          ? Row(
                              children: [
                                Expanded(
                                  child: enhancedTextField(
                                    context: context,
                                    controller: controller.doctorNameController,
                                    labelText: "Enter name here...",
                                    prefixIcon: FontAwesomeIcons.idCardClip,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: enhancedTextField(
                                    context: context,
                                    controller: controller.addressController,
                                    labelText: 'Enter address here...',
                                    prefixIcon: FontAwesomeIcons.locationDot,
                                    textInputAction: TextInputAction.done,
                                    maxLines: 1,
                                  ),
                                ),
                                const SizedBox(width: 16),

                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        ColorConfig.lightPrimaryColor,
                                        ColorConfig.lightPrimaryColor.withValues(alpha: 0.8),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () {
                                        if (controller.isLoadingAddDoctor.value) {
                                          return;
                                        } else if (controller.doctorNameController.text.isEmpty) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(
                                            message:
                                                'Please enter ${PreferenceUtils.getDoctorNameLabel()}',
                                          );
                                        } else if (controller.tempSelectedList.isEmpty) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(
                                            message:
                                                "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
                                          );
                                        } else {
                                          controller.addDoctor(context);
                                        }
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(12),
                                        child: FaIcon(
                                          FontAwesomeIcons.solidFloppyDisk,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                enhancedTextField(
                                  context: context,
                                  controller: controller.doctorNameController,
                                  labelText: "Enter name here...",
                                  prefixIcon: FontAwesomeIcons.idCardClip,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 16),
                                enhancedTextField(
                                  context: context,
                                  controller: controller.addressController,
                                  labelText: 'Enter address here...',
                                  prefixIcon: FontAwesomeIcons.locationDot,
                                  textInputAction: TextInputAction.done,
                                  maxLines: 3,
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (controller.isLoadingAddDoctor.value) {
                                        return;
                                      } else if (controller.doctorNameController.text.isEmpty) {
                                        CustomSnackBarHelper.showGetXCustomSnackBar(
                                          message:
                                              'Please enter ${PreferenceUtils.getDoctorNameLabel()}',
                                        );
                                      } else if (controller.tempSelectedList.isEmpty) {
                                        CustomSnackBarHelper.showGetXCustomSnackBar(
                                          message:
                                              "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
                                        );
                                      } else {
                                        controller.addDoctor(context);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Save Doctor'),
                                  ),
                                ),
                              ],
                            ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      );
    });
  }

  Widget enhancedTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    TextInputAction? textInputAction,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withCustomOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        textInputAction: textInputAction,
        maxLines: maxLines,
        onChanged: (value) {
          if (value.trim().isEmpty && value.isNotEmpty) {
            controller.clear();
            return;
          }

          if (onChanged != null) {
            onChanged(value);
          }
        },
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            if (newValue.text.trim().isEmpty && newValue.text.isNotEmpty) {
              return oldValue;
            }
            return newValue;
          }),
        ],
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            child: FaIcon(prefixIcon, size: 20, color: Theme.of(context).primaryColor),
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

  Widget categoryUI(bool isLandscape) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 12 : 20),
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: isLandscape ? 8 : 16),
      decoration: BoxDecoration(
        color: ColorConfig.white,
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isLandscape ? 6 : 8),
                decoration: BoxDecoration(
                  color: ColorConfig.lightPrimaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FaIcon(
                  FontAwesomeIcons.shapes,
                  size: isLandscape ? 16 : 20,
                  color: ColorConfig.lightPrimaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                PreferenceUtils.getProductCategoryTitleLabel(),
                style: TextStyle(
                  fontSize: isLandscape ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  setState(() {
                    isSearchAndCategoryVisible = !isSearchAndCategoryVisible;
                  });
                },
                child: AnimatedRotation(
                  turns: isSearchAndCategoryVisible ? 0.0 : 0.5,
                  duration: const Duration(milliseconds: 200),
                  child: FaIcon(
                    FontAwesomeIcons.chevronUp,
                    color: ColorConfig.lightPrimaryColor,
                    size: isLandscape ? 16 : 20,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isLandscape ? 12 : 16),
          categoryWidget(isLandscape),
        ],
      ),
    );
  }

  Widget categoryWidget(bool isLandscape) {
    return Obx(() {
      if (controller.isCategoryLoading.value) {
        return Container(
          height: isLandscape ? 40 : 50,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(),
        );
      } else if (controller.categoryList.isEmpty) {
        return Container(
          height: isLandscape ? 40 : 50,
          alignment: Alignment.center,
          child: Text(
            'No categories available.',
            style: TextStyle(fontSize: isLandscape ? 14 : 16, color: Colors.grey[600]),
          ),
        );
      } else {
        return SizedBox(
          height: isLandscape ? 36 : 44,
          child: ListView.builder(
            controller: categoryScrollController,
            scrollDirection: Axis.horizontal,
            itemCount: controller.categoryList.length,
            itemBuilder: (context, index) {
              final product = controller.categoryList[index];
              return Obx(() {
                final isSelected = controller.selectedCategoryIDProduct.value == product.value;
                return GestureDetector(
                  onTap: () {
                    controller.filterProductListByCategory(product.value, product.name);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12.0),
                    padding: EdgeInsets.symmetric(
                      horizontal: isLandscape ? 16 : 20,
                      vertical: isLandscape ? 8 : 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                ColorConfig.lightPrimaryColor,
                                ColorConfig.lightPrimaryColor.withValues(alpha: 0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : Colors.grey[50],
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.grey.shade200,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.black87,
                          fontSize: isLandscape ? 12 : 14,
                          letterSpacing: 1,
                        ),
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

  Widget productList() {
    return Obx(() {
      if (controller.isLoading.value && controller.actualProductList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Please wait while fetch data...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      } else {
        return productListUI();
      }
    });
  }

  Widget productListUI() {
    return controller.categoryWiseProductList.isEmpty
        ? Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            decoration: BoxDecoration(
              color: ColorConfig.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
            ),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    getMessageForStatusCode(204),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          )
        : ListView.builder(
            controller: doctorScrollController,
            itemCount: controller.categoryWiseProductList.length,
            itemBuilder: (context, index) {
              return _buildProductItemList(index, context);
            },
          );
  }

  Widget _buildProductItemList(int index, BuildContext context) {
    if (index < controller.categoryWiseProductList.length) {
      final item = controller.categoryWiseProductList[index];
      var image = item.image;
      return Obx(() {
        final isSelected = controller.isItemSelected(index);
        return GestureDetector(
          onTap: () {
            controller.toggleSelectedItem(index, !isSelected);
          },
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? ColorConfig.lightPrimaryColor : Colors.grey.shade200,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withCustomOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: GestureDetector(
                    onTap: () {
                      _showImageDialog(image, context);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomNetworkImage(imageUrl: image),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis, 
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    controller.toggleSelectedItem(index, !isSelected);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    height: 24,
                    width: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: isSelected ? ColorConfig.lightPrimaryColor : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.grey[400]!,
                        width: 2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: ColorConfig.lightPrimaryColor.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      });
    } else {
      return const SizedBox();
    }
  }

  void _showImageDialog(String img, BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Container(
              constraints: const BoxConstraints(maxHeight: 500),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withCustomOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomNetworkImage(imageUrl: img, fit: BoxFit.contain),
              ),
            ),
          ),
        );
      },
    );
  }
}
