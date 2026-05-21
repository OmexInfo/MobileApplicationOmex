import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:omex_admin_exam/interviewer/screen/welcome_screen.dart';

import '../../../core/utils/custom_snackbar.dart';
import '../../../interviewer/model/education_model.dart';
import '../../../interviewer/model/language_model.dart';
import '../../../interviewer/model/level_model.dart';
import '../../admin/controller/data_mode_controller.dart';
import '../../notification_send.dart';

class RegistrationController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final dobController = TextEditingController();
  final addressController = TextEditingController();
  final totalExpController = TextEditingController();

  String? selectedLanguageDocId;
  String? selectedExpLevelDocId;
  var gender = ''.obs;

  RxString experienceLevel = 'Please Experience Level'.obs;
  Rxn<Language> selectedLanguage = Rxn<Language>();
  RxString languageId = ''.obs;
  RxString langName = ''.obs;
  RxList<Level> selectedLevels = <Level>[].obs;

  RxList<EducationModel> educations = <EducationModel>[].obs;

  RxString deviceName = 'Unknown'.obs;
  RxString deviceType = 'Unknown'.obs;
  RxString ipAddress = 'Unknown'.obs;
  // RxDouble latitude = 0.0.obs;
  // RxDouble longitude = 0.0.obs;
  String fcmToken = '';
  // final NotificationSend send = NotificationSend();
  // RxBool isLocationLoading = false.obs;
  RxBool isLoading = false.obs;

  final DataModeAdminPanelController dataModeAdminPanelController = Get.put(
    DataModeAdminPanelController(),
  );
  final DataModeInterviewPanelController dataModeInterviewPanelController =
      Get.put(DataModeInterviewPanelController());
  // RxString locationStatus = 'Getting location...'.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    // await Future.wait([fetchDeviceInfo(), fetchIPAddress(), fetchLocation()]);
    await Future.wait([fetchDeviceInfo(), fetchIPAddress()]);
  }

  String generateSecretKey() {
    final random = Random();
    int key = random.nextInt(1000000);
    return key.toString().padLeft(6, '0');
  }

  Future<void> fetchDeviceInfo() async {
    try {
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceName.value = androidInfo.model;
        deviceType.value = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceName.value = iosInfo.name;
        deviceType.value = 'iOS ${iosInfo.systemVersion}';
      } else if (Platform.isWindows) {
        final windowsInfo = await deviceInfo.windowsInfo;
        deviceName.value = windowsInfo.computerName;
        deviceType.value = 'Windows';
      } else if (Platform.isMacOS) {
        final macInfo = await deviceInfo.macOsInfo;
        deviceName.value = macInfo.computerName;
        deviceType.value = 'macOS';
      } else if (Platform.isLinux) {
        final linuxInfo = await deviceInfo.linuxInfo;
        deviceName.value = linuxInfo.prettyName;
        deviceType.value = 'Linux';
      }
    } catch (e) {
      print('Error fetching device info: $e');

      deviceName.value = 'Unknown Device';
      deviceType.value = 'Unknown OS';
    }
  }

  // Future<void> fetchLocation() async {
  //   try {
  //     isLocationLoading.value = true;
  //     // locationStatus.value = 'Checking location services...';
  //
  //     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //     if (!serviceEnabled) {
  //       // locationStatus.value = 'Location services disabled';
  //       _showLocationError(
  //         'Location services are disabled. Please enable location services in your device settings.',
  //       );
  //       return;
  //     }
  //
  //     // locationStatus.value = 'Checking permissions...';
  //
  //     LocationPermission permission = await Geolocator.checkPermission();
  //
  //     if (permission == LocationPermission.denied) {
  //       permission = await Geolocator.requestPermission();
  //       if (permission == LocationPermission.denied) {
  //         // locationStatus.value = 'Location permission denied';
  //         _showLocationError(
  //           'Location permission denied. Please grant location permission to continue.',
  //         );
  //         return;
  //       }
  //     }
  //
  //     if (permission == LocationPermission.deniedForever) {
  //       // locationStatus.value = 'Location permission permanently denied';
  //       _showLocationError(
  //         'Location permission permanently denied. Please enable location permission from app settings.',
  //       );
  //       return;
  //     }
  //
  //     // locationStatus.value = 'Getting your location...';
  //
  //     Position position = await Geolocator.getCurrentPosition(
  //       desiredAccuracy: LocationAccuracy.high,
  //       timeLimit: Duration(seconds: 15),
  //     );
  //
  //     latitude.value = position.latitude;
  //     longitude.value = position.longitude;
  //     // locationStatus.value = 'Location obtained successfully';
  //
  //     print('Location obtained: ${position.latitude}, ${position.longitude}');
  //   } catch (e) {
  //     print('Error fetching location: $e');
  //     // locationStatus.value = 'Failed to get location';
  //
  //     if (e is LocationServiceDisabledException) {
  //       _showLocationError(
  //         'Location services are disabled. Please enable them in settings.',
  //       );
  //     } else if (e is PermissionDeniedException) {
  //       _showLocationError(
  //         'Location permission denied. Please grant permission to continue.',
  //       );
  //     } else if (e is TimeoutException) {
  //       _showLocationError('Location request timed out. Please try again.');
  //     } else {
  //       _showLocationError('Failed to get location: ${e.toString()}');
  //       print('Failed to get location: ${e.toString()}');
  //     }
  //
  //     latitude.value = 0.0;
  //     longitude.value = 0.0;
  //   } finally {
  //     isLocationLoading.value = false;
  //   }
  // }

  // void _showLocationError(String message) {
  //   SnackbarUtil.show(
  //     title: 'Location Error',
  //     message: message,
  //     backgroundColor: Colors.orange,
  //   );
  // }

  // Future<void> retryLocation() async {
  //   await fetchLocation();
  // }

  Future<void> fetchIPAddress() async {
    try {
      final response = await http
          .get(
            Uri.parse('https://api.ipify.org?format=json'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = response.body;
        final ipMatch = RegExp(r'"ip":"([^"]+)"').firstMatch(data);
        if (ipMatch != null) {
          ipAddress.value = ipMatch.group(1) ?? 'Unknown';
        } else {
          ipAddress.value = 'Failed to parse IP';
        }
      } else {
        ipAddress.value = 'Failed to fetch IP';
      }
    } catch (e) {
      print('Error fetching IP address: $e');
      ipAddress.value = 'Network Error';
    }
  }

  Future<void> pickDate(BuildContext context) async {
    DateTime initialDate;

    if (dobController.text.isNotEmpty) {
      try {
        initialDate = DateFormat("dd-MM-yyyy").parse(dobController.text);
      } catch (e) {
        initialDate = DateTime(1999, 1, 1);
      }
    } else {
      initialDate = DateTime(1999, 1, 1);
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dobController.text = DateFormat("dd-MM-yyyy").format(picked);
    }
  }

  Future<void> submitForm({String? documentId}) async {
    if (nameController.text.trim().isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter name.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (emailController.text.trim().isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter email.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (mobileController.text.trim().isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter mobile number.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (gender.value.isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please select gender.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (dobController.text.isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter date of birth.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (addressController.text.trim().isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter address.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (totalExpController.text.trim().isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please enter total experience.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (selectedLanguage.value == null) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please select a language.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (educations.isEmpty) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Please add at least one education.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (!GetUtils.isEmail(emailController.text)) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Invalid email format.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (!GetUtils.isPhoneNumber(mobileController.text)) {
      SnackbarUtil.show(
        title: 'Error',
        message: 'Invalid phone number format.',
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    // if (isLocationLoading.value) {
    //   SnackbarUtil.show(
    //     title: 'Please Wait',
    //     message: 'Still getting your location. Please wait...',
    //     backgroundColor: Colors.orange,
    //   );
    //   return;
    // }

    if (formKey.currentState!.validate()) {
      try {
        isLoading.value = true;
        final now = DateTime.now();
        final date = "${now.day}-${now.month}-${now.year}";
        final time = "${now.hour}:${now.minute}:${now.second}";
        if (documentId != null) {
          // Update existing document
          await FirebaseFirestore.instance
              .collection(dataModeInterviewPanelController.mainUserRootName)
              .doc('interviewer')
              .collection('registration')
              .doc(documentId)
              .update({
                'name': nameController.text,
                'email': emailController.text,
                'mobile': mobileController.text,
                'dob': dobController.text,
                'address': addressController.text,
                'experience_level': experienceLevel.value,
                'language_id': languageId.value,
                'language': selectedLanguage.value?.name ?? '',
                'experience_level_id': selectedExpLevelDocId,
                'total_experience': totalExpController.text,
                'educations':
                    educations
                        .map(
                          (e) => {
                            'course': e.course,
                            'institute': e.institute,
                            'cgpa': e.cgpa,
                            'year': e.year,
                          },
                        )
                        .toList(),
                'gender': gender.value,
                // You can update other fields if needed
              });

          SnackbarUtil.show(
            title: "Success",
            message: "Profile updated successfully.",
            backgroundColor: Colors.green,
          );

          Get.back();
        } else {
          final docRef = await FirebaseFirestore.instance
              .collection(dataModeInterviewPanelController.mainUserRootName)
              .doc('interviewer')
              .collection('registration')
              .add({
                'name': nameController.text,
                'email': emailController.text,
                'mobile': mobileController.text,
                'dob': dobController.text,
                'address': addressController.text,
                'experience_level': experienceLevel.value,
                'language_id': languageId.value,
                'language': selectedLanguage.value?.name ?? '',
                'experience_level_id': selectedExpLevelDocId,
                'total_experience': totalExpController.text,
                'secret_key': generateSecretKey(),
                'educations':
                    educations
                        .map(
                          (e) => {
                            'course': e.course,
                            'institute': e.institute,
                            'cgpa': e.cgpa,
                            'year': e.year,
                          },
                        )
                        .toList(),
                'created_at': "$date $time",
                'verification_status': 'pending',
                'gender': gender.value,
                'ip_address': ipAddress.value,
                'device_name': deviceName.value,
                'device_type': deviceType.value,
                // 'latitude': latitude.value,
                // 'longitude': longitude.value,
                'fcm_token': fcmToken,
                // 'location_status': locationStatus.value,
              });

          final String documentId = docRef.id;
          print("Document added with ID: $documentId");

          clearAllController();
          Get.offAll(() => WelcomeScreen(documentId: documentId));
          // send.sendNotificationToAdmin(
          //   "Registration Complete",
          //   "${nameController.text}complete its registration please check",
          // );
          updateFCMToken(documentId);

          SnackbarUtil.show(
            title: "Success",
            message: "Registration submitted successfully.",
            backgroundColor: Colors.green,
          );
        }
      } catch (e) {
        print('Error submitting form: $e');
        SnackbarUtil.show(
          title: "Error",
          message: "Failed to submit registration. Please try again.",
          backgroundColor: Colors.redAccent,
        );
      } finally {
        isLoading.value = false;
      }
    }
  }

  Future<void> updateFCMToken(String interviewerId) async {
    try {
      await FirebaseMessaging.instance.deleteToken();

      String? token = await FirebaseMessaging.instance.getToken();
      print(token);
      if (token != null) {
        await FirebaseFirestore.instance
            .collection(dataModeInterviewPanelController.mainUserRootName)
            .doc('interviewer')
            .collection('registration')
            .doc(interviewerId)
            .update({'fcm_token': token});

        print("✅ FCM Token updated for $interviewerId");
      } else {
        print("⚠️ Token is null");
      }
    } catch (e) {
      print("❌ Failed to update token: $e");
    }
  }

  void clearAllController() {
    nameController.clear();
    emailController.clear();
    mobileController.clear();
    dobController.clear();
    addressController.clear();
    experienceLevel.value = 'Please Experience Level';
    selectedLanguage.value = null;
    languageId.value = '';
    totalExpController.clear();
    educations.clear();
    gender.value = '';
    // isLocationLoading.value = false;
    // locationStatus.value = 'Getting location...';
  }
}
