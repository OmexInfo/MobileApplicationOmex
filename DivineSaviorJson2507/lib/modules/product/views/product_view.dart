import 'package:divine_savior_2507/modules/product/controllers/home_view_controller.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_full_screen_image_latest2.dart';
import 'package:divine_savior_2507/widget/widget/custom_network_image.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/color_config.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final HomeViewController controller = Get.find<HomeViewController>();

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

    return Stack(
      children: [
        SafeArea(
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
                              child: searchBarUI(context, isLandscape),
                            ),
                            AnimatedSlide(
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeInOutCubic,
                              offset: const Offset(0, 0),
                              child: categoryUI(context, isLandscape),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              recentDoctorUILatest(),
              productList(),
            ],
          ),
        ),
        Positioned(
          bottom: 30,
          right: 20,
          child: Column(
            children: [
              enhancedFAB(
                context: context,
                icon: FontAwesomeIcons.solidEye,
                onPressed: () {
                  if (controller.tempSelectedListVisual.isEmpty) {
                    CustomSnackBarHelper.showGetXCustomSnackBar(
                      message:
                          "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CustomFullScreenImageLatest2(
                          doctorID: "",
                          list: controller.tempSelectedListVisual,
                          initialIndex: 0,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              enhancedFAB(
                context: context,
                icon: FontAwesomeIcons.solidFloppyDisk,
                onPressed: () {
                  if (controller.tempSelectedListVisual.isEmpty) {
                    CustomSnackBarHelper.showGetXCustomSnackBar(
                      message:
                          "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
                    );
                  } else {
                    showMultipleAddAccountBottomDialog(context);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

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
              "All ${PreferenceUtils.getProductCategoryTitleLabel()}",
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

  Widget enhancedFAB({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: ColorConfig.lightPrimaryColor.withCustomOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        heroTag: UniqueKey(),
        onPressed: onPressed,
        backgroundColor: ColorConfig.lightPrimaryColor,
        elevation: 0,
        child: FaIcon(icon, color: Colors.white),
      ),
    );
  }

  void showMultipleAddAccountBottomDialog(BuildContext context) {
    String nameErrorMsg = '';
    String addressErrorMsg = '';

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      builder: (BuildContext context) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      FaIcon(
                        FontAwesomeIcons.userPlus,
                        size: 20,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${PreferenceUtils.getAddUserLabel()} Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  enhancedTextField(
                    context: context,
                    controller: controller.nameCategoryController,
                    labelText: "Enter name here...",
                    prefixIcon: FontAwesomeIcons.idCardClip,
                    errorText: nameErrorMsg,
                    textInputAction: TextInputAction.next,
                    onChanged: (value) => drNameText(value, controller.nameCategoryController.text),
                  ),
                  const SizedBox(height: 10),
                  enhancedTextField(
                    context: context,
                    controller: controller.addressCategoryController,
                    labelText: 'Enter address here...',
                    prefixIcon: FontAwesomeIcons.locationDot,
                    errorText: addressErrorMsg,
                    textInputAction: TextInputAction.done,
                    maxLines: 3,
                    onChanged: (value) =>
                        drAddressText(value, controller.addressCategoryController.text),
                  ),
                  const SizedBox(height: 16),
                  Visibility(
                    visible: controller.addACAPIErrorMSg.isNotEmpty,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withCustomOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withCustomOpacity(0.3)),
                      ),
                      child: Text(
                        controller.addACAPIErrorMSg,
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: controller.addACAPIErrorMSg.isNotEmpty,
                    child: const SizedBox(height: 16),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              controller.nameCategoryController.clear();
                              nameErrorMsg = '';
                              controller.addressCategoryController.clear();
                              addressErrorMsg = '';
                              controller.addACAPIErrorMSg = '';
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Expanded(
                      //   child: CustomButton(
                      //     buttonText: 'Save & Preview',
                      //     onPressed: () async {
                      //       if (controller.nameCategoryController.text.isEmpty) {
                      //         nameErrorMsg =
                      //             "Please enter ${PreferenceUtils.getProductNameLabel()}";
                      //       } else {
                      //         await controller.insertDoctorAPICall(
                      //           context,
                      //           "",
                      //           controller.nameCategoryController.text,
                      //           controller.addressCategoryController.text,
                      //           PreferenceUtils.getLoginUserId(),
                      //           PreferenceUtils.getLoginUserId(),
                      //           jsonEncode(controller.tempSelectedListVisual),
                      //         );
                      //       }
                      //     },
                      //     isLoading: controller.isAddAnotherACLoading,
                      //     isDisable: controller.isDisable.value,
                      //   ),
                      // ),
                      Expanded(
                        flex: 3,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Theme.of(context).primaryColor,
                          ),
                          child: TextButton(
                            onPressed: () async {
                              setState(() {
                                nameErrorMsg = '';
                                addressErrorMsg = '';
                              });

                              if (controller.nameCategoryController.text.isEmpty) {
                                setState(() {
                                  nameErrorMsg =
                                      "Please enter ${PreferenceUtils.getDoctorNameLabel()}";
                                });
                                CustomSnackBarHelper.showGetXCustomSnackBar(message: nameErrorMsg);
                                return;
                              }
                              if (controller.addressCategoryController.text.isEmpty) {
                                setState(() {
                                  addressErrorMsg =
                                      "Please enter ${PreferenceUtils.getAddressNameLabel()}";
                                });
                                CustomSnackBarHelper.showGetXCustomSnackBar(
                                  message: addressErrorMsg,
                                );
                                return;
                              }
                              if (controller.tempSelectedListVisual.isEmpty) {
                                CustomSnackBarHelper.showGetXCustomSnackBar(
                                  message:
                                      "Please Select At least One ${PreferenceUtils.getProductCategoryTitleLabel()}.",
                                );
                                return;
                              }


                              await controller.addDoctorCategory(context);
                              nameErrorMsg = '';
                              addressErrorMsg = '';
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Save & Preview',
                              style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget enhancedTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    required String errorText,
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
        onChanged: onChanged,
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

  Widget categoryUI(BuildContext context, bool isLandscape) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 12 : 20),
      margin: EdgeInsets.fromLTRB(
        isLandscape ? 16 : 16,
        isLandscape ? 0 : 0,
        isLandscape ? 16 : 16,
        isLandscape ? 10 : 10,
      ),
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
                  color: ColorConfig.lightPrimaryColor.withCustomOpacity(0.1),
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
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        );
      } else {
        return SizedBox(
          height: isLandscape ? 36 : 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: controller.categoryList.length,
            itemBuilder: (context, index) {
              final product = controller.categoryList[index];
              return Obx(() {
                final isSelected = controller.selectedCategoryIDProduct.value == product.value;
                return GestureDetector(
                  onTap: () {
                    controller.productSearchController.clear();
                    controller.filterProductListByCategoryVisual(product.value, product.name);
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
                                ColorConfig.lightPrimaryColor.withCustomOpacity(0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : Colors.grey[50],
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(
                        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.grey[200]!,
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

  void onSearchTextChanged(String newText, String value) {
    final query = newText.toLowerCase();
    final trimmed = value.replaceFirst(RegExp(r'^\s+'), '');

    controller.categoryWiseProductListVisual.assignAll(
      controller.actualProductList.where((product) {
        return product.productName.toLowerCase().contains(query) &&
            (product.categoryId.toLowerCase().contains(controller.selectedCategoryIDProduct) ||
                controller.selectedCategoryIDProduct.value == "0");
      }),
    );

    if (value != trimmed) {
      controller.productSearchController.text = trimmed;
      controller.productSearchController.selection = TextSelection.fromPosition(
        TextPosition(offset: trimmed.length),
      );
    }
  }

  Widget searchBarUI(BuildContext context, isLandscape) {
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
        controller: controller.productSearchController,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey[600]),
        decoration: InputDecoration(
          hintText: "search visual here...",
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

  Widget productList() {
    return Obx(() {
      if (controller.isLoading.value && controller.actualProductList.isEmpty) {
        return Expanded(
          child: Center(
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
          ),
        );
      } else {
        return productListUI();
      }
    });
  }

  Widget productListUI() {
    return controller.categoryWiseProductListVisual.isEmpty
        ? Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                color: ColorConfig.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Center(
                child: Text(
                  getMessageForStatusCode(204),
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
            ),
          )
        : Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ListView.builder(
                controller: doctorScrollController,
                itemCount: controller.categoryWiseProductListVisual.length,
                itemBuilder: (context, index) {
                  return productItemList(index, context);
                },
              ),
            ),
          );
  }

  Widget productItemList(int index, BuildContext context) {
    if (index < controller.categoryWiseProductListVisual.length) {
      final item = controller.categoryWiseProductListVisual[index];
      var image = item.image;
      return Obx(() {
        final isSelected = controller.isItemSelectedProduct(index);
        return GestureDetector(
          onTap: () {
            controller.toggleSelectedItemProduct(index, !isSelected);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorConfig.white,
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
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      imageDialog(image, context);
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
                    controller.toggleSelectedItemProduct(index, !isSelected);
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

  void imageDialog(String img, BuildContext context) {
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

  void drNameText(String newText, String value) {
    final trimmed = value.replaceFirst(RegExp(r'^\s+'), '');

    if (value != trimmed) {
      controller.nameCategoryController.text = trimmed;
      controller.nameCategoryController.selection = TextSelection.fromPosition(
        TextPosition(offset: trimmed.length),
      );
    }
  }

  void drAddressText(String newText, String value) {
    final trimmed = value.replaceFirst(RegExp(r'^\s+'), '');

    if (value != trimmed) {
      controller.addressCategoryController.text = trimmed;
      controller.addressCategoryController.selection = TextSelection.fromPosition(
        TextPosition(offset: trimmed.length),
      );
    }
  }
}
