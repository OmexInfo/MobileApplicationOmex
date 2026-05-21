import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:divine_savior_2507/model/doctor_list_response.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

import '../../../data/repositories/product_repository.dart';
import '../../../model/doctor_product_view_response.dart';
import '../../../widget/widget/custom_snackbar.dart';

class FullscreenProductViewController extends GetxController {
  final ProductRepository productRepository;

  FullscreenProductViewController({required this.productRepository});

  Doctor? doctorDetails;
  var productIDs = <String>[];
  var categoryIDs = <String>[];
  var categoryNames = <String>[];
  var productNames = <String>[];
  var imageUrls = <String>[].obs;
  var product3DImageList = <String>[];
  late PageController pageController;
  var isLoading = false.obs;
  final currentPage = 0.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null) {
      doctorDetails = Get.arguments;
      pageController = PageController(initialPage: currentPage.value);
      // fetchAllProductImage(doctorDetails!.id);
      fetchAllProductImageFromJson(doctorDetails!.id);
    }
  }
  Future<void> fetchAllProductImageFromJson(String doctorID) async {
    try {
      isLoading.value = true;

      // build file path (example)
      final directory = await getApplicationDocumentsDirectory();
      final folderPath = '${directory.path}/api_data';
      final doctorsFolderPath = '$folderPath/doctors';
      String cleanDoctorName = doctorDetails!.text
          .replaceAll(RegExp(r'[^\w\s-]'), '')
          .replaceAll(RegExp(r'\s+'), '_')
          .trim();

      final filePath = '$doctorsFolderPath/${cleanDoctorName}_${doctorDetails!.id}.json';
      final file = File(filePath);

      if (await file.exists()) {
        String jsonString = await file.readAsString();
        final jsonData = json.decode(jsonString);

        DoctorProductViewResponse response = DoctorProductViewResponse.fromJson(jsonData);

        if (response.statusCode == 200 && response.status == 'OK') {
          final data = response.data;

          if (data.isNotEmpty) {
            productIDs = data.map((item) => item.productIds).expand((ids) => ids).toList();
            categoryIDs = data.map((item) => item.categoryIds).expand((ids) => ids).toList();
            categoryNames = data.map((item) => item.categoryNames).expand((names) => names).toList();
            productNames = data.map((item) => item.productNames).expand((names) => names).toList();
            imageUrls.value = data.map((item) => item.productImages).expand((imgs) => imgs).toList();
            product3DImageList = data.map((item) => item.threeDUrl).expand((urls) => urls).toList();

            startAutoSlide();
          }
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response.message);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(
            message: "File not found: $filePath");
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }



  void startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (currentPage.value < imageUrls.length - 1) {
        currentPage.value++;
      } else {
        currentPage.value = 0;
      }
      if (pageController.hasClients) {
        pageController.animateToPage(currentPage.value, duration: const Duration(milliseconds: 400), curve: Curves.easeIn);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
