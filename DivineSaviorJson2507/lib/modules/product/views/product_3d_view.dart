import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:o3d/o3d.dart';

import '../../../utils/color_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/internet_connection_manager.dart';
import '../../../utils/preference_utils.dart';
import '../../../widget/widget/custom_app_bar.dart';
import '../../../widget/widget/custom_msg_show.dart';

class Product3DViewScreen extends StatefulWidget {
  const Product3DViewScreen({super.key});

  @override
  State<Product3DViewScreen> createState() => _Product3DViewScreenState();
}

class _Product3DViewScreenState extends State<Product3DViewScreen> {
  InternetConnectionManager internetConnectionManager = InternetConnectionManager();
  bool? isInternetConnectionChecker;
  bool isLoadingContain = false;
  String threeDImage = '';
  bool is3D = false;

  @override
  void initState() {
    super.initState();
    threeDImage = Get.arguments?['3DImage'] ?? "";
    is3D = Get.arguments?["is3D"] ?? false;
    internetConnectionManager.checkInternetConnection(() {
      if (mounted) {
        setState(() {
          isInternetConnectionChecker = internetConnectionManager.internetCheck;
          if (isInternetConnectionChecker != null && isInternetConnectionChecker!) {
            if (mounted) {
              setState(() {
                isLoadingContain = true;
              });
            }

            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                setState(() {
                  isLoadingContain = false;
                });
              }
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConfig.bgColor,
      appBar: CustomAppBar(title: "${PreferenceUtils.getProductCategoryTitleLabel()} 3D Image"),
      body: buildUIContent(),
    );
  }

  Widget buildUIContent() {
    if (isInternetConnectionChecker == null) {
      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(ColorConfig.endGrColor), strokeWidth: 3));
    } else if (!isInternetConnectionChecker!) {
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: 'Retry',
        msgText: Constants.networkTitleMsg,
        additionalText: Constants.networkMsg,
        onPressed: () {},
      );
    } else {
      return isLoadingContain
          ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(ColorConfig.endGrColor), strokeWidth: 3))
          : is3D
          ? O3D.network(
              onWebViewCreated: (view) {
                if (view.isBlank! || view.isNull) {
                  Navigator.of(context).pop(true);
                }
              },
              loading: Loading.eager,
              reveal: Reveal.auto,
              autoPlay: true,
              src: threeDImage,
            )
          : Image.network(threeDImage);
    }
  }
}
