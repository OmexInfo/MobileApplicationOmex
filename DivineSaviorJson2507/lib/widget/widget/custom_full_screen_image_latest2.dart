import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:divine_savior_2507/model/product_response.dart';
import 'package:divine_savior_2507/model/simple_common_response.dart';
import 'package:divine_savior_2507/utils/color_config.dart';
import 'package:divine_savior_2507/utils/constants.dart';
import 'package:divine_savior_2507/widget/widget/custom_app_bar.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:photo_view/photo_view.dart';

import '../../data/providers/dio_client.dart';
import '../../utils/network.dart';
import '../../utils/preference_utils.dart';
import '../../utils/url.dart';

class CustomFullScreenImageLatest2 extends StatefulWidget {
  final String? doctorID;
  final List<Product> list;
  final int initialIndex;

  const CustomFullScreenImageLatest2({
    super.key,
    this.doctorID,
    required this.list,
    required this.initialIndex,
  });

  @override
  State<CustomFullScreenImageLatest2> createState() => _CustomFullScreenImageLatestState();
}

class _CustomFullScreenImageLatestState extends State<CustomFullScreenImageLatest2> {
  late PageController _pageController;

  final RxInt currentIndex = 0.obs;
  final RxString productName = ''.obs;
  final RxBool isAppBarVisible = true.obs;

  bool _isPrecached = false;

  void _toggleAppBarVisibility() {
    isAppBarVisible.value = !isAppBarVisible.value;
  }

  @override
  void initState() {
    super.initState();
    currentIndex.value = widget.initialIndex;
    productName.value = widget.list[widget.initialIndex].productName;
    _pageController = PageController(initialPage: widget.initialIndex);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  bool isNetworkUrl(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isPrecached) {
      for (var product in widget.list) {
        final imagePath = product.image;

        if (isNetworkUrl(imagePath)) {
          precacheImage(CachedNetworkImageProvider(imagePath), context);
        } else {
          precacheImage(FileImage(File(imagePath)), context);
        }
      }
      _isPrecached = true;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    super.dispose();
  }

  Future<void> insertProductAPICall(String productID, String categoryId) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrListProductViewID': "",
          'MstrDoctorID': widget.doctorID,
          'ProductID': productID,
          'CategoreyID': categoryId,
          'CreatedBy': PreferenceUtils.getLoginUserId(),
        };

        var json = await DioClient().post(insertProductURL, param);
        SimpleCommonResponse response = SimpleCommonResponse.fromJson(json);

        if (response.statusCode != 200 || response.status != 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return PopScope(
        canPop: true,
        onPopInvoked: (didPop) async {
          if (didPop) {
            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
          }
        },
        child: Obx(
          () => Scaffold(
            backgroundColor: ColorConfig.bgColor,
            appBar: isAppBarVisible.value
                ? CustomAppBar(title: PreferenceUtils.getProductCategoryTitleLabel())
                : null,

            body: Stack(
              children: [
                GestureDetector(
                  onTap: _toggleAppBarVisibility,
                  child: Container(
                    color: ColorConfig.bgColor,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: widget.list.length,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        currentIndex.value = index;
                        productName.value = widget.list[index].productName;

                        if ((widget.doctorID ?? '').isNotEmpty && index < widget.list.length) {
                          insertProductAPICall(
                            widget.list[index].productId,
                            widget.list[index].categoryId,
                          );
                        }
                      },
                      itemBuilder: (context, index) {
                        final mediaQuery = MediaQuery.of(context);
                        final orientation = mediaQuery.orientation;
                        final screenWidth = mediaQuery.size.width;
                        final isTablet = mediaQuery.size.shortestSide >= 600;

                        double imageWidth;
                        BoxFit fitStyle;

                        if (orientation == Orientation.portrait) {
                          imageWidth = isTablet ? screenWidth : screenWidth;
                          fitStyle = BoxFit.fitWidth;
                        } else {
                          imageWidth = isTablet
                              ? screenWidth * 0.85
                              : screenWidth * 0.75; // Tablet: 60%, Mobile: 80%
                          fitStyle = BoxFit.fill;
                        }
                        final imagePath = widget.list[index].image;

                        return PhotoView.customChild(
                          backgroundDecoration: const BoxDecoration(color: ColorConfig.bgColor),
                          child: Center(
                            child: imagePath.startsWith("http")
                                ? CachedNetworkImage(
                                    imageUrl: imagePath,
                                    width: imageWidth,
                                    fit: fitStyle,
                                  )
                                : Image.file(
                                    File(imagePath),
                                    width: imageWidth,
                                    fit: fitStyle,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/no_image.png',
                                        width: imageWidth,
                                        fit: fitStyle,
                                      );
                                    },
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(bottom: 15, left: 0, right: 0, child: Obx(() => _buildIndicator())),
              ],
            ),
          ),
        ),
      );
    } catch (e, stack) {
      if (kDebugMode) {
        print("Error in build: $e\n$stack");
      }
      return const Scaffold(body: Center(child: Text('Error loading image viewer.')));
    }
  }

  Widget _buildIndicator() {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < widget.list.length; i++)
              Obx(
                () => Container(
                  margin: const EdgeInsets.all(2.5),
                  height: i == currentIndex.value ? 7 : 5,
                  width: i == currentIndex.value ? 7 : 5,
                  decoration: BoxDecoration(
                    color: i == currentIndex.value
                        ? ColorConfig.endGrColor
                        : ColorConfig.lightPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
