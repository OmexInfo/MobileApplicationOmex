import 'package:divine_savior_2507/model/doctor_list_response.dart';
import 'package:divine_savior_2507/modules/doctor/controllers/edit_doctor_controller.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/color_config.dart';
import '../../../utils/preference_utils.dart';
import '../../../widget/widget/custom_network_image.dart';

class EditDoctorView extends StatefulWidget {
  final Doctor? doctor;

  const EditDoctorView({super.key, required this.doctor});

  @override
  State<EditDoctorView> createState() => _EditDoctorViewState();
}

class _EditDoctorViewState extends State<EditDoctorView> {
  final EditDoctorController controller = Get.put(EditDoctorController());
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
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text('Edit Doctor'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                isSearchAndCategoryVisible = !isSearchAndCategoryVisible;
              });
            },
            icon: AnimatedRotation(
              turns: isSearchAndCategoryVisible ? 0.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: FaIcon(FontAwesomeIcons.chevronUp, color: ColorConfig.white, size: 20),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Column(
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
                              CustomInputField(
                                controller: controller.doctorNameController,
                                labelText: "Doctor name...",
                                icon: FontAwesomeIcons.userDoctor,
                              ),
                              const SizedBox(height: 16),
                              CustomInputField(
                                controller: controller.addressController,
                                labelText: "Doctor address...",
                                icon: FontAwesomeIcons.locationDot,
                              ),
                              const SizedBox(height: 10),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),

            categoryUI(),
            const SizedBox(height: 10),
            productList(),
            const SizedBox(height: 0),
            // Obx(
            //   () => ElevatedButton(
            //     onPressed: controller.isLoadingUpdate.value ? null : controller.updateDoctor,
            //     child: controller.isLoadingUpdate.value
            //         ? const CircularProgressIndicator(color: ColorConfig.white)
            //         : const Text('Update Doctor'),
            //   ),
            // ),
            Obx(
              () => Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: ColorConfig.lightPrimaryColor,
                ),
                child: TextButton(
                  onPressed: controller.isLoadingUpdate.value ? null : controller.updateDoctor,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: controller.isLoadingUpdate.value
                      ? const CircularProgressIndicator(color: ColorConfig.white)
                      : Text(
                          'Update Doctor',
                          style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: false,
          child: Text(
            PreferenceUtils.getProductCategoryTitleLabel(),
            style: const TextStyle(
              color: ColorConfig.black,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ).marginOnly(left: 10, top: 5),
        ),
        categoryWidget(),
      ],
    );
  }

  Widget categoryWidget() {
    return Obx(() {
      if (controller.isCategoryLoading.value) {
        return const Center(child: CircularProgressIndicator());
      } else if (controller.categoryList.isEmpty) {
        return const Center(child: Text('No categories available.'));
      } else {
        return SizedBox(
          height: 45,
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                          letterSpacing: 1,
                          fontWeight: FontWeight.w200,
                          color: isSelected ? Colors.white : Colors.black87,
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
      if (controller.isLoadingUpdate.value && controller.actualProductList.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text('Please wait while fetch data...'),
          ),
        );
      } else {
        return _productListUI();
      }
    });
  }

  Widget _productListUI() {
    return controller.categoryWiseProductList.isEmpty
        ? Expanded(
            child: Center(
              child: Text(
                getMessageForStatusCode(204),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ColorConfig.gray,
                ),
              ),
            ),
          )
        : Expanded(
            child: ListView.builder(
              controller: doctorScrollController,

              itemCount: controller.categoryWiseProductList.length,
              itemBuilder: (context, index) {
                return _buildProductItemList(index);
              },
            ),
          );
  }

  Widget _buildProductItemList(int index) {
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
              mainAxisAlignment: MainAxisAlignment.start,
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
                      // _showImageDialog(image);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomNetworkImage(imageUrl: image),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.normal,
                          color: ColorConfig.black,
                        ),
                      ),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.normal,
                          color: ColorConfig.gray,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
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
      }); //controller.toggleSelectedItem(index, val!);
    } else {
      return const SizedBox();
    }
  }
}

class CustomInputField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final IconData icon;

  const CustomInputField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^\s'))],
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey[600]),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            child: FaIcon(icon, size: 20, color: Theme.of(context).primaryColor),
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: Colors.grey[300]!),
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
}
