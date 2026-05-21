import 'package:divine_savior_2507/model/doctor_list_response.dart';
import 'package:divine_savior_2507/modules/product/views/product_3d_view.dart';
import 'package:divine_savior_2507/utils/color_config.dart';
import 'package:divine_savior_2507/widget/widget/custom_full_screen_image_latest.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/utility.dart';
import '../controllers/fullscreen_product_view_controller.dart';

class FullscreenProductView extends GetView<FullscreenProductViewController> {
  final Doctor doctorDetails;

  const FullscreenProductView({super.key, required this.doctorDetails});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(doctorDetails.text, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        foregroundColor: Colors.black87,
        surfaceTintColor: Colors.transparent,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading product details...',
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
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 20.0),
                    elevation: 4,
                    shadowColor: Colors.black.withCustomOpacity(0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorConfig.white,
                        border: Border.all(color: Colors.grey.shade200, width: 1.5),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: ColorConfig.lightPrimaryColor.withCustomOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: FaIcon(
                                    FontAwesomeIcons.solidCircleUser,
                                    color: ColorConfig.lightPrimaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Customer Information',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            enhancedInfoRow(
                              FontAwesomeIcons.idCardClip,
                              'Name',
                              controller.doctorDetails!.text,
                            ),
                            const SizedBox(height: 12),
                            enhancedInfoRow(
                              FontAwesomeIcons.locationDot,
                              'Address',
                              controller.doctorDetails!.doctorAddress,
                            ),
                            const SizedBox(height: 12),
                            enhancedInfoRow(
                              FontAwesomeIcons.userTie,
                              'Created By',
                              controller.doctorDetails!.username,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: ColorConfig.white,
                    border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: ColorConfig.lightPrimaryColor.withCustomOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: FaIcon(
                                FontAwesomeIcons.solidImages,
                                color: ColorConfig.lightPrimaryColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Product Gallery',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: ColorConfig.brightPrimaryColor.withCustomOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Obx(
                                () => Text(
                                  '${controller.currentPage.value + 1}/${controller.imageUrls.length}',
                                  style: TextStyle(
                                    color: ColorConfig.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 320,
                        margin: const EdgeInsets.symmetric(horizontal: 20.0),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: Colors.grey[200]!, width: 1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: PageView.builder(
                            controller: controller.pageController,
                            itemCount: controller.imageUrls.length,
                            onPageChanged: (index) {
                              controller.currentPage.value = index;
                            },
                            itemBuilder: (context, index) {
                              String image3DUrl = index < controller.product3DImageList.length
                                  ? controller.product3DImageList[index]
                                  : "";

                              return GestureDetector(
                                onTap: () {
                                  Get.to(
                                    () => CustomFullScreenImageLatest(
                                      initialIndex: index,
                                      list: controller.imageUrls,
                                    ),
                                  );
                                },
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      height: double.infinity,
                                      child: Center(
                                        child: Hero(
                                          tag: 'product_image_$index',
                                          child: buildImage(controller.imageUrls[index]),
                                        ),
                                      ),
                                    ),
                                    if (image3DUrl.isNotEmpty)
                                      Positioned(
                                        top: 16,
                                        right: 16,
                                        child: GestureDetector(
                                          onTap: () {
                                            if (image3DUrl.contains('.glb')) {
                                              Get.to(
                                                () => const Product3DViewScreen(),
                                                arguments: {'3DImage': image3DUrl, "is3D": true},
                                              );
                                            } else {
                                              Get.to(
                                                () => const Product3DViewScreen(),
                                                arguments: {'3DImage': image3DUrl, "is3D": false},
                                              );
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withCustomOpacity(0.2),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Image.asset(
                                              "assets/icon/ic_360.png",
                                              width: 30,
                                              height: 30,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withCustomOpacity(0.7),
                                            ],
                                          ),
                                          borderRadius: const BorderRadius.only(
                                            bottomLeft: Radius.circular(12),
                                            bottomRight: Radius.circular(12),
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16.0,
                                          horizontal: 20.0,
                                        ),
                                        child: Text(
                                          controller.productNames[index],
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.0,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.5,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              controller.imageUrls.length,
                              (index) => Obx(
                                () => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                  height: 8.0,
                                  width: controller.currentPage.value == index ? 24.0 : 8.0,
                                  decoration: BoxDecoration(
                                    color: controller.currentPage.value == index
                                        ? ColorConfig.lightPrimaryColor
                                        : ColorConfig.brightPrimaryColor.withCustomOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12.0),
                                    boxShadow: controller.currentPage.value == index
                                        ? [
                                            BoxShadow(
                                              color: ColorConfig.lightPrimaryColor
                                                  .withCustomOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          );
        }
      }),
    );
  }

  Widget enhancedInfoRow(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          FaIcon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$title: ',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
