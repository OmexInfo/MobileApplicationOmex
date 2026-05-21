import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/component/permission.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/profile/profile_controller.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/preference_utils.dart';
import '../../widget/custom_app_bar.dart';
import '../../widget/custom_button.dart';

class ProfileViewNewScreen extends StatefulWidget {
  const ProfileViewNewScreen({super.key});

  @override
  State<ProfileViewNewScreen> createState() => _ProfileViewNewScreenState();
}

class _ProfileViewNewScreenState extends State<ProfileViewNewScreen> {
  final ProfileController _controller = Get.put(ProfileController());

  bool _isLoading = false;
  final bool _isDisable = false;

  bool _isConnected = true; // Assume connected initially

  File? _image;

  final ImagePicker _picker = ImagePicker();

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
        File name = File(pickedFile.name);
        int dotIndex = name.toString().lastIndexOf('.');
        if (dotIndex != -1 && dotIndex < name.toString().length - 1) {
          String extension = name.toString().substring(dotIndex + 1);
          _controller.imageExt = ".$extension".replaceAll('\'', '');
        }
        _controller.isImageUpload = true;
      } else {
        if (kDebugMode) {
          print('No image selected.');
        }
      }
    });

    try {
      _controller.imageURL = await _convertImageToBase64();
      if (kDebugMode) {
        print(_controller.imageURL);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error: $e");
      }
    }
  }

  Future<void> _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = (connectivityResult != ConnectivityResult.none);
    });
  }

  Future<String> _convertImageToBase64() async {
    List<int> imageBytes = await _image!.readAsBytes();
    String base64Image = base64Encode(imageBytes);
    return base64Image;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    CustomPermission.checkAndRequestPermissions(context);
    // Check initial connectivity
    _checkConnectivity();

    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.fetchUserProfile();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _controller.fullNameController.dispose();
    _controller.userNameController.dispose();
    _controller.mobileNoController.dispose();
    _controller.emailIdController.dispose();
    _controller.addressController.dispose();
    _controller.stateController.dispose();
    _controller.cityController.dispose();
    _controller.newPasswordController.dispose();
    _controller.confirmPasswordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        HomeController controller = Get.put(HomeController());
        try {
          await Future.wait([
            controller.fetchUserProfile(),
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
          ]);

          if (kDebugMode) {
            print("Dash controller All API calls completed");
          }
        } catch (error) {
          //if (kDebugMode) {
          //print("Error occurred: $error");
          await Future.wait([
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
          ]);
          //}
        }
      },
      child: Scaffold(
          appBar: const CustomAppBar(
            title: 'Profile',
          ),
          body: Obx(() {
            return _isConnected
                ? _controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator()) // Show loading indicator
                    : SafeArea(
                        child: SingleChildScrollView(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.black,
                                          width: 2.0,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 50,
                                        backgroundColor: Colors.grey[300],
                                        backgroundImage: _image != null
                                            ? FileImage(_image!) // Use FileImage if _image is not null
                                            : (_controller.networkImage.isNotEmpty
                                                    ? NetworkImage(_controller.networkImage) // Use _networkImage if not empty
                                                    : const AssetImage('assets/images/ic_default_user_icon.png'))
                                                as ImageProvider, // Use NetworkImage as a fallback
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                              //color: Colors.black,
                                              width: 2.0,
                                            ),
                                            shape: BoxShape.circle,
                                            color: Theme.of(context).primaryColor // Background color of the camera icon
                                            ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 20,
                                          color: Colors.white,
                                          icon: const Icon(Icons.edit),
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (BuildContext context) {
                                                return _pickImageDialog();
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 23,
                                ),
                                TextFormField(
                                  //onChanged: (value) {
                                  //  _handleUsername();
                                  //},
                                  enabled: false,
                                  controller: _controller.userNameController,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(50),
                                  ],
                                  decoration: InputDecoration(
                                      //contentPadding: const EdgeInsets.symmetric(
                                      //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                      labelText: 'UserName',
                                      prefixIcon: const Icon(Icons.person),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8.0),
                                        //borderSide: BorderSide(color: _controller.borderColor)
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8.0),
                                        //borderSide: BorderSide(color: _controller.borderColor)
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                      errorMaxLines: 2,
                                      errorText: _controller.usernameErrorText.isNotEmpty ? _controller.usernameErrorText : null),
                                  //style: const TextStyle(color: Colors.grey),
                                ),
                                const SizedBox(
                                  height: 23,
                                ),
                                TextFormField(
                                  enabled: true,
                                  onChanged: (value) {
                                    _handleFullName();
                                  },
                                  controller: _controller.fullNameController,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(255),
                                  ],
                                  decoration: InputDecoration(
                                    //contentPadding: const EdgeInsets.symmetric(
                                    //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                    labelText: 'FullName',
                                    prefixIcon: const Icon(Icons.person),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: BorderSide(color: _controller.borderColor),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                    errorMaxLines: 2,
                                    errorText: _controller.fullNameErrorText.isNotEmpty ? _controller.fullNameErrorText : null,
                                  ),
                                  //style: const TextStyle(color: Colors.black),
                                ),
                                const SizedBox(
                                  height: 23,
                                ),
                                TextFormField(
                                  enabled: true,
                                  onChanged: (value) {
                                    _handleMobileNo();
                                  },
                                  controller: _controller.mobileNoController,
                                  textInputAction: TextInputAction.next,
                                  //keyboardType: Platform.isAndroid ? TextInputType.number : TextInputType.text,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                  // Allows numeric input with signs and decimals
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  decoration: InputDecoration(
                                    //contentPadding: const EdgeInsets.symmetric(
                                    //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                    labelText: 'Mobile No',
                                    prefixIcon: const Icon(Icons.phone_android),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: BorderSide(color: _controller.borderColor),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                    errorMaxLines: 2,
                                    errorText: _controller.mobileNoErrorText.isNotEmpty ? _controller.mobileNoErrorText : null,
                                  ),
                                  //style: const TextStyle(color: Colors.black),
                                ),
                                const SizedBox(
                                  height: 23,
                                ),
                                TextFormField(
                                  enabled: true,
                                  onChanged: (value) {
                                    _handleEmailId();
                                  },
                                  controller: _controller.emailIdController,
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(255),
                                  ],
                                  decoration: InputDecoration(
                                    //contentPadding: const EdgeInsets.symmetric(
                                    //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                    labelText: 'Email Id',
                                    prefixIcon: const Icon(Icons.email),
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                    errorMaxLines: 2,
                                    errorText: _controller.emailIdErrorText.isNotEmpty ? _controller.emailIdErrorText : null,
                                  ),
                                  //style: const TextStyle(color: Colors.black),
                                ),
                                const Visibility(
                                  visible: false,
                                  child: SizedBox(
                                    height: 20,
                                  ),
                                ),
                                Visibility(
                                  visible: false,
                                  child: TextFormField(
                                    enabled: true,
                                    controller: _controller.addressController,
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(255),
                                    ],
                                    decoration: const InputDecoration(
                                      //contentPadding: const EdgeInsets.symmetric(
                                      //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                      labelText: 'Address',
                                      prefixIcon: Icon(Icons.location_on_sharp),
                                      border: OutlineInputBorder(),
                                    ),
                                    //style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                                const Visibility(
                                  visible: false,
                                  child: SizedBox(
                                    height: 20,
                                  ),
                                ),
                                Visibility(
                                  visible: false,
                                  child: TextFormField(
                                    enabled: true,
                                    controller: _controller.stateController,
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(255),
                                    ],
                                    decoration: const InputDecoration(
                                      //contentPadding: const EdgeInsets.symmetric(
                                      //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                      labelText: 'State',
                                      prefixIcon: Icon(Icons.location_on_sharp),
                                      border: OutlineInputBorder(),
                                    ),
                                    //style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                                const Visibility(
                                  visible: false,
                                  child: SizedBox(
                                    height: 20,
                                  ),
                                ),
                                Visibility(
                                  visible: false,
                                  child: TextFormField(
                                    enabled: true,
                                    maxLines: null,
                                    controller: _controller.cityController,
                                    textInputAction: TextInputAction.done,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(255),
                                    ],
                                    decoration: const InputDecoration(
                                      //contentPadding: const EdgeInsets.symmetric(
                                      //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                                      labelText: 'City',
                                      prefixIcon: Icon(Icons.location_on_sharp),
                                      border: OutlineInputBorder(),
                                    ),
                                    //style: const TextStyle(color: Colors.black),
                                  ),
                                ),
                                Visibility(
                                  visible: true,
                                  child: CheckboxListTile(
                                    //dense: false,
                                    title: const Text('Change Password'),
                                    value: _controller.isPasswordChange,
                                    onChanged: (value) {
                                      setState(() {
                                        _controller.isPasswordChange = value!;
                                        _controller.newPasswordController.text = '';
                                        _controller.confirmPasswordController.text = '';
                                      });
                                    },
                                    controlAffinity: ListTileControlAffinity.leading,
                                    contentPadding: EdgeInsets.zero,
                                    visualDensity: const VisualDensity(horizontal: -4.0, vertical: -4.0),
                                  ),
                                ),
                                Visibility(
                                  visible: _controller.isPasswordChange,
                                  child: Column(
                                    children: [
                                      const Visibility(
                                        visible: true,
                                        child: SizedBox(
                                          height: 23,
                                        ),
                                      ),
                                      Visibility(
                                        visible: true,
                                        child: TextFormField(
                                          onChanged: (value) {
                                            _handleNewPassword();
                                          },
                                          enabled: true,
                                          controller: _controller.newPasswordController,
                                          textInputAction: TextInputAction.next,
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(12),
                                          ],
                                          decoration: InputDecoration(
                                              labelText: "New Password",
                                              prefixIcon: const Icon(Icons.lock),
                                              border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                                              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                              suffixIcon: Visibility(
                                                visible: false,
                                                child: Padding(
                                                  padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                                                  child: GestureDetector(
                                                    onTap: _newToggleObscured,
                                                    child: Icon(
                                                      _controller.isNewObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                                      size: 24,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              errorMaxLines: 2,
                                              errorText: _controller.newPasswordErrorText.isNotEmpty ? _controller.newPasswordErrorText : null),
                                          obscureText: _controller.isNewObscured,
                                        ),
                                      ),
                                      const Visibility(
                                        visible: true,
                                        child: SizedBox(
                                          height: 23,
                                        ),
                                      ),
                                      Visibility(
                                        visible: true,
                                        child: TextFormField(
                                          enabled: true,
                                          onChanged: (value) {
                                            _handleConfirmPassword();
                                          },
                                          controller: _controller.confirmPasswordController,
                                          textInputAction: TextInputAction.done,
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(12),
                                          ],
                                          decoration: InputDecoration(
                                            labelText: "Confirm Password",
                                            prefixIcon: const Icon(Icons.lock),
                                            border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                                            errorMaxLines: 2,
                                            errorText: _controller.confirmPasswordErrorText.isNotEmpty ? _controller.confirmPasswordErrorText : null,
                                            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                            suffixIcon: Visibility(
                                              visible: false,
                                              child: Padding(
                                                padding: const EdgeInsets.fromLTRB(0, 0, 4, 0),
                                                child: GestureDetector(
                                                  onTap: _confirmToggleObscured,
                                                  child: Icon(
                                                    _controller.isConfirmObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                                                    size: 24,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          obscureText: _controller.isConfirmObscured,
                                        ),
                                      ),
                                      const Visibility(
                                        visible: true,
                                        child: SizedBox(
                                          height: 23,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                CustomButton(
                                  buttonText: 'Update',
                                  onPressed: () {
                                    //_validation();

                                    if (_controller.isPasswordChange) {
                                      _validationWithCheckChangePassword();
                                    } else {
                                      _validationWithoutCheckChangePassword();
                                    }
                                  },
                                  //isLoading: _profileController.isLoading.value
                                  isLoading: _isLoading,
                                  isDisable: _isDisable,
                                )
                              ],
                            ),
                          ),
                        ),
                      )
                : CustomMsgShow(
                    imagePath: 'assets/images/ic_no_internet.png',
                    buttonText: 'Retry',
                    msgText: Constants.networkTitleMsg,
                    additionalText: Constants.networkMsg,
                    onPressed: () {},
                  );
          })),
    );
  }

  void _newToggleObscured() {
    setState(() {
      _controller.isNewObscured = !_controller.isNewObscured;
    });
  }

  void _confirmToggleObscured() {
    setState(() {
      _controller.isConfirmObscured = !_controller.isConfirmObscured;
    });
  }

  void _handleFullName() {
    if (_controller.fullNameController.text.isEmpty) {
      setState(() {
        _controller.fullNameErrorText = 'Please enter full name';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.fullNameErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleMobileNo() {
    if (_controller.mobileNoController.text.isEmpty) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter mobile no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.mobileNoController.text.length < 10) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter 10 digit mobile no';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.mobileNoErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleEmailId() {
    if (_controller.emailIdController.text.isEmpty) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter email id';
        _controller.borderColor = Colors.red;
      });
    } else if (!_controller.validateEmail(_controller.emailIdController.text)) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter valid email id';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.emailIdErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleNewPassword() {
    if (_controller.newPasswordController.text.isEmpty) {
      setState(() {
        _controller.newPasswordErrorText = 'Please enter new password';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.newPasswordErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleConfirmPassword() {
    if (_controller.confirmPasswordController.text.isEmpty) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Please enter confirm password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text != _controller.newPasswordController.text) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Confirm password & new password does not match';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.confirmPasswordErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _validationWithCheckChangePassword() async {
    if (_controller.userNameController.text.isEmpty) {
      setState(() {
        _controller.usernameErrorText = 'Please enter user name';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.fullNameController.text.isEmpty) {
      setState(() {
        _controller.fullNameErrorText = 'Please enter full name';
        _controller.borderColor = Colors.red;
      });
    }
    if (_controller.mobileNoController.text.isEmpty) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter mobile no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.mobileNoController.text.length < 10) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter 10 digit mobile no';
        _controller.borderColor = Colors.red;
      });
    }
    if (_controller.emailIdController.text.isEmpty) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter email id';
        _controller.borderColor = Colors.red;
      });
    } else if (!_controller.validateEmail(_controller.emailIdController.text)) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter valid email id';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.newPasswordController.text.isEmpty) {
      setState(() {
        _controller.newPasswordErrorText = 'Please enter new password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text.isEmpty) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Please enter confirm password';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.confirmPasswordController.text != _controller.newPasswordController.text) {
      setState(() {
        _controller.confirmPasswordErrorText = 'Confirm password & new password does not match';
        _controller.borderColor = Colors.red;
      });
    } else {
      //setState(() {
      //  _profileController.isLoading.value = true;
      //});

      setState(() {
        _isLoading = true;
        _isLoading = true;
      });

      try {
        await _controller.profileUpdate(
            _controller.fullNameController.text,
            _controller.userNameController.text,
            _controller.emailIdController.text,
            _controller.mobileNoController.text,
            _controller.confirmPasswordController.text,
            PreferenceUtils.getLoginUserId(),
            _controller.isPasswordChange,
            _controller.imageURL,
            _controller.imageExt,
            _controller.isImageUpload);
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _validationWithoutCheckChangePassword() async {
    if (_controller.userNameController.text.isEmpty) {
      setState(() {
        _controller.usernameErrorText = 'Please enter user name';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.fullNameController.text.isEmpty) {
      setState(() {
        _controller.fullNameErrorText = 'Please enter full name';
        _controller.borderColor = Colors.red;
      });
    }
    if (_controller.mobileNoController.text.isEmpty) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter mobile no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.mobileNoController.text.length < 10) {
      setState(() {
        _controller.mobileNoErrorText = 'Please enter 10 digit mobile no';
        _controller.borderColor = Colors.red;
      });
    }
    if (_controller.emailIdController.text.isEmpty) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter email id';
        _controller.borderColor = Colors.red;
      });
    } else if (!_controller.validateEmail(_controller.emailIdController.text)) {
      setState(() {
        _controller.emailIdErrorText = 'Please enter valid email id';
        _controller.borderColor = Colors.red;
      });
    } else {
      //setState(() {
      //  _profileController.isLoading.value = true;
      //});

      setState(() {
        _isLoading = true;
        _isLoading = true;
      });

      try {
        await _controller.profileUpdate(
            _controller.fullNameController.text,
            _controller.userNameController.text,
            _controller.emailIdController.text,
            _controller.mobileNoController.text,
            _controller.confirmPasswordController.text,
            PreferenceUtils.getLoginUserId(),
            _controller.isPasswordChange,
            _controller.imageURL,
            _controller.imageExt,
            _controller.isImageUpload);
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _pickImageDialog() {
    return AlertDialog(
      title: const Text(
        'Take Photo/Choose Photo',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            dense: false,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            leading: const Icon(Icons.camera),
            title: const Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              _getImage(ImageSource.camera);
            },
          ),
          const SizedBox(
            height: 10,
          ),
          ListTile(
            dense: false,
            visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
            leading: const Icon(Icons.photo),
            title: const Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              _getImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }
}
