import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:divine_savior_2507/utils/constants.dart';
import 'package:divine_savior_2507/utils/preference_utils.dart';
import 'package:divine_savior_2507/utils/utility.dart';
import 'package:divine_savior_2507/widget/widget/custom_msg_show.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/color_config.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends StatefulWidget {
  ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final ProfileController controller = Get.find<ProfileController>();

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    controller.userNameController.text = PreferenceUtils.getLoginUserName();
    controller.fullNameController.text = PreferenceUtils.getLoginFullName();
    controller.mobileNoController.text = PreferenceUtils.getLoginMobileNo();
    controller.emailIdController.text = PreferenceUtils.getLoginEmail();
    controller.fetchUserProfileJson();
  }

  Future<void> getImage(ImageSource source, BuildContext context) async {
    final pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      String fileName = pickedFile.name;
      int dotIndex = fileName.lastIndexOf('.');
      String extension = (dotIndex != -1 && dotIndex < fileName.length - 1)
          ? ".${fileName.substring(dotIndex + 1)}"
          : "";
      controller.imageExt = extension.replaceAll('\'', '');
      controller.isImageUpload.value = true;

      try {
        List<int> imageBytes = await imageFile.readAsBytes();
        String base64Image = base64Encode(imageBytes);
        controller.imageURL = base64Image;
        controller.profileImageValue.value = '$base64Image';
        await controller.profileImageUpdate();
      } catch (e) {
        if (kDebugMode) {
          print("Error converting image or uploading: $e");
        }
      }
    } else {
      if (kDebugMode) {
        print('No image selected.');
      }
    }
  }

  bool checkImageUrlType(String imageUrl) {
    if (imageUrl.isEmpty) return false;

    // Check if Base64
    final base64Regex = RegExp(r'^data:image\/[a-zA-Z]+;base64,');
    if (base64Regex.hasMatch(imageUrl)) {
      return false;
    }

    // Check if URL
    final uri = Uri.tryParse(imageUrl);
    if (uri != null && (uri.isScheme("http") || uri.isScheme("https"))) {
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        Get.back();
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: Obx(() {
          if (!controller.isInternetConnectionChecker.value) {
            return CustomMsgShow(
              imagePath: 'assets/images/ic_no_internet.png',
              buttonText: 'Retry',
              msgText: Constants.networkTitleMsg,
              additionalText: Constants.networkMsg,
              onPressed: () {
                controller.internetConnectionManager.checkInternetConnection(() {
                  if (context.mounted) {
                    controller.isInternetConnectionChecker.value =
                        controller.internetConnectionManager.internetCheck;
                    if (controller.isInternetConnectionChecker.value) {
                      controller.fetchUserProfileJson();
                    }
                  }
                });
              },
            );
          } else if (controller.isLoading.value && controller.fullNameController.text.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading profile...',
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
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    // Profile Picture Section (unchanged)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: ColorConfig.white,
                        border: Border.all(color: Colors.grey.shade200, width: 1.5),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: FaIcon(
                                  FontAwesomeIcons.solidCircleUser,
                                  color: Theme.of(context).primaryColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Profile Picture',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Profile image code remains the same...
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.black, width: 2.0),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withCustomOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Obx(() {
                                      final imageUrl = controller.profileImageValue.value;
                                      return PreferenceUtils.getProfileURL().isEmpty &&
                                              imageUrl.isEmpty
                                          ? CircleAvatar(
                                              radius: 55,
                                              backgroundColor: Colors.black.withAlpha(
                                                (0.75 * 255).toInt(),
                                              ),
                                              child: Text(
                                                PreferenceUtils.getLoginUserName().isNotEmpty
                                                    ? PreferenceUtils.getLoginUserName()
                                                          .characters
                                                          .first
                                                          .toUpperCase()
                                                    : 'Null',
                                                style: const TextStyle(
                                                  fontSize: 45.0,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            )
                                          : CircleAvatar(
                                              radius: 55,
                                              backgroundColor: Colors.grey[300],
                                              backgroundImage: imageUrl.isNotEmpty
                                                  ? CachedNetworkImageProvider(imageUrl)
                                                  : const AssetImage(
                                                          'assets/images/ic_user_icon.png',
                                                        )
                                                        as ImageProvider,
                                              child: imageUrl.isNotEmpty
                                                  ? checkImageUrlType(imageUrl)
                                                        ? CachedNetworkImage(
                                                            imageUrl: imageUrl,
                                                            imageBuilder:
                                                                (context, imageProvider) =>
                                                                    Container(
                                                                      decoration: BoxDecoration(
                                                                        shape: BoxShape.circle,
                                                                        image: DecorationImage(
                                                                          image: imageProvider,
                                                                          fit: BoxFit.cover,
                                                                        ),
                                                                      ),
                                                                    ),
                                                            placeholder: (context, url) =>
                                                                const CircularProgressIndicator(),
                                                            errorWidget: (context, url, error) =>
                                                                const Icon(
                                                                  Icons.error,
                                                                  size: 25,
                                                                  color: Colors.black,
                                                                ),
                                                          )
                                                        : ClipOval(
                                                            child: Image.memory(
                                                              base64Decode(imageUrl),
                                                              width: Get.width,
                                                              height: Get.height,
                                                              fit: BoxFit.cover,
                                                            ),
                                                          )
                                                  : null,
                                            );
                                    }),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 5,
                                    child: Container(
                                      height: 36,
                                      width: 36,
                                      decoration: BoxDecoration(
                                        border: Border.all(width: 3, color: Colors.white),
                                        shape: BoxShape.circle,
                                        color: Theme.of(context).primaryColor,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withCustomOpacity(0.2),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        iconSize: 15,
                                        color: Colors.white,
                                        icon: const FaIcon(FontAwesomeIcons.penToSquare),
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return pickImageDialog(context);
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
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
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: FaIcon(
                                  FontAwesomeIcons.solidUser,
                                  color: Theme.of(context).primaryColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Personal Information',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          enhancedTextField(
                            context: context,
                            controller: controller.userNameController,
                            labelText: 'Username',
                            prefixIcon: FontAwesomeIcons.solidUser,
                            errorText: controller.usernameErrorText,
                            enabled: false,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [LengthLimitingTextInputFormatter(50)],
                          ),
                          const SizedBox(height: 15),
                          enhancedTextField(
                            context: context,
                            controller: controller.fullNameController,
                            labelText: 'Full Name',
                            prefixIcon: FontAwesomeIcons.idCardClip,
                            errorText: controller.fullNameErrorText,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => controller.validateField('fullName', value),
                          ),
                          const SizedBox(height: 15),
                          enhancedTextField(
                            context: context,
                            controller: controller.mobileNoController,
                            labelText: 'Mobile Number',
                            prefixIcon: FontAwesomeIcons.mobile,
                            errorText: controller.mobileNoErrorText,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (value) => controller.validateField('mobile', value),
                          ),
                          const SizedBox(height: 15),
                          enhancedTextField(
                            context: context,
                            controller: controller.emailIdController,
                            labelText: 'Email Address',
                            prefixIcon: FontAwesomeIcons.solidEnvelope,
                            errorText: controller.emailIdErrorText,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.emailAddress,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(100),
                              FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            ],
                            onChanged: (value) => controller.validateField('email', value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Password Change Section with Enhanced Validation
                    Container(
                      decoration: BoxDecoration(
                        color: ColorConfig.white,
                        border: Border.all(color: Colors.grey.shade200, width: 1.5),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Column(
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                controller.isPasswordChange.value =
                                    !controller.isPasswordChange.value;
                                if (!controller.isPasswordChange.value) {
                                  controller.newPasswordController.value.text = '';
                                  controller.confirmPasswordController.value.text = '';
                                  controller.newPasswordErrorText.value = '';
                                  controller.confirmPasswordErrorText.value = '';
                                }
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: controller.isPasswordChange.value
                                      ? const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          topRight: Radius.circular(16),
                                        )
                                      : BorderRadius.circular(16),
                                ),
                                child: Obx(
                                  () => Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Theme.of(
                                            context,
                                          ).primaryColor.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: FaIcon(
                                          FontAwesomeIcons.userLock,
                                          color: Theme.of(context).primaryColor,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Change Password',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey[900],
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              controller.isPasswordChange.value
                                                  ? 'Not changing password? Just close this.'
                                                  : 'Tap to update your password',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AnimatedRotation(
                                        turns: controller.isPasswordChange.value ? 0 : 0.0,
                                        duration: const Duration(milliseconds: 300),
                                        child: FaIcon(
                                          controller.isPasswordChange.value
                                              ? FontAwesomeIcons.angleUp
                                              : FontAwesomeIcons.angleRight,
                                          size: 20,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Obx(
                            () => AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                              height: controller.isPasswordChange.value ? null : 0,
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 300),
                                opacity: controller.isPasswordChange.value ? 1.0 : 0.0,
                                child: controller.isPasswordChange.value
                                    ? Container(
                                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                                        child: Column(
                                          children: [
                                            const SizedBox(height: 20),
                                            // New Password Field with visibility toggle and validation
                                            enhancedTextField(
                                              context: context,
                                              controller: controller.newPasswordController.value,
                                              labelText: 'New Password',
                                              prefixIcon: FontAwesomeIcons.lock,
                                              errorText: controller.newPasswordErrorText,
                                              textInputAction: TextInputAction.next,
                                              inputFormatters: [
                                                LengthLimitingTextInputFormatter(20),
                                              ],
                                              onChanged: (value) =>
                                                  controller.validateField('newPassword', value),
                                              obscureText: controller.isNewObscured.value,
                                              suffixIcon: IconButton(
                                                icon: FaIcon(
                                                  controller.isNewObscured.value
                                                      ? FontAwesomeIcons.eye
                                                      : FontAwesomeIcons.eyeSlash,
                                                  size: 16,
                                                  color: Colors.grey[600],
                                                ),
                                                onPressed: controller.toggleNewPasswordVisibility,
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            // Confirm Password Field with visibility toggle and validation
                                            enhancedTextField(
                                              context: context,
                                              controller:
                                                  controller.confirmPasswordController.value,
                                              labelText: 'Confirm Password',
                                              prefixIcon: FontAwesomeIcons.lock,
                                              errorText: controller.confirmPasswordErrorText,
                                              textInputAction: TextInputAction.done,
                                              inputFormatters: [
                                                LengthLimitingTextInputFormatter(20),
                                              ],
                                              onChanged: (value) => controller.validateField(
                                                'confirmPassword',
                                                value,
                                              ),
                                              obscureText: controller.isConfirmObscured.value,
                                              suffixIcon: IconButton(
                                                icon: FaIcon(
                                                  controller.isConfirmObscured.value
                                                      ? FontAwesomeIcons.eye
                                                      : FontAwesomeIcons.eyeSlash,
                                                  size: 16,
                                                  color: Colors.grey[600],
                                                ),
                                                onPressed:
                                                    controller.toggleConfirmPasswordVisibility,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Update Profile Button with form validation
                    Obx(
                      () => Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: controller.isFormValid && !controller.isLoading.value
                              ? Theme.of(context).primaryColor
                              : Colors.grey[400],
                        ),
                        child: TextButton(
                          onPressed: controller.isLoading.value
                              ? null
                              : () {
                                  if (controller.validateAllFields()) {
                                    if (controller.isPasswordChange.value) {
                                      controller.validationWithCheckChangePassword();
                                    } else {
                                      controller.validationWithoutCheckChangePassword();
                                    }
                                  }
                                },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: controller.isLoading.value
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
                                  'Update Profile',
                                  style: GoogleFonts.poppins(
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
              ),
            );
          }
        }),
      ),
    );
  }

  Widget pickImageDialog(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 10,
      backgroundColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Colors.grey[50]!],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withCustomOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: FaIcon(
                FontAwesomeIcons.cameraRetro,
                size: 32,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose Photo Source',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Select how you\'d like to add your photo',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: imageSourceOption(context, FontAwesomeIcons.camera, 'Camera', () {
                    Navigator.pop(context);
                    getImage(ImageSource.camera, context);
                  }),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: imageSourceOption(context, FontAwesomeIcons.solidImages, 'Gallery', () {
                    Navigator.pop(context);
                    getImage(ImageSource.gallery, context);
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget imageSourceOption(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: ColorConfig.white,
          border: Border.all(color: Colors.grey.shade200, width: 1.5),
          borderRadius: BorderRadius.circular(12.0),
        ),

        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withCustomOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: FaIcon(icon, size: 24, color: Theme.of(context).primaryColor),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget enhancedTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String labelText,
    IconData? prefixIcon,
    required RxString errorText,
    bool enabled = true,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextInputAction? textInputAction,
    Function(String)? onChanged,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    return Obx(
      () => Container(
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
        child: TextFormField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          textInputAction: textInputAction,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: enabled ? Colors.black87 : Colors.grey[600],
          ),
          decoration: InputDecoration(
            labelText: labelText,
            labelStyle: TextStyle(
              color: errorText.value.isEmpty ? Colors.grey[600] : Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              child: FaIcon(
                prefixIcon,
                size: 20,
                color: errorText.value.isEmpty ? Theme.of(context).primaryColor : Colors.red,
              ),
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(
                color: errorText.value.isEmpty
                    ? (labelText == 'Username' && !enabled
                          ? Theme.of(context).primaryColor
                          : Colors.grey[200]!)
                    : Colors.red,
                width: errorText.value.isEmpty ? (labelText == 'Username' && !enabled ? 2 : 1) : 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(
                color: errorText.value.isEmpty
                    ? (labelText == 'Username' && !enabled
                          ? Theme.of(context).primaryColor
                          : Colors.grey[200]!)
                    : Colors.red,
                width: errorText.value.isEmpty ? (labelText == 'Username' && !enabled ? 2 : 1) : 2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(
                color: errorText.value.isEmpty ? Theme.of(context).primaryColor : Colors.red,
                width: 2,
              ),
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
              borderSide: BorderSide(
                color: labelText == 'Username' && !enabled
                    ? Theme.of(context).primaryColor
                    : Colors.grey[300]!,
                width: labelText == 'Username' && !enabled ? 2 : 1,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            // Show error text
            errorText: errorText.value.isEmpty ? null : errorText.value,
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
