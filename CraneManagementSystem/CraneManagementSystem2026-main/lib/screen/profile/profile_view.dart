import 'dart:convert';
import 'dart:io';

import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfileViewScreen extends StatefulWidget {
  const ProfileViewScreen({super.key});

  @override
  State<ProfileViewScreen> createState() => _ProfileViewScreenState();
}

class _ProfileViewScreenState extends State<ProfileViewScreen> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _mobileNoController = TextEditingController();
  final TextEditingController _emailIdController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  //final String _networkImage =
  //    'https://img.freepik.com/free-photo/painting-mountain-lake-with-mountain-background_188544-9126.jpg?w=1380&t=st=1707993544~exp=1707994144~hmac=d5e5b429b3c60363fe04e12644df423bffe6f0915d8ac62aad8d6793e7806f5a';

  final String _networkImage = '';

  File? _image;

  final ImagePicker _picker = ImagePicker();

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
        if (kDebugMode) {
          print(_image);
        }
      } else {
        if (kDebugMode) {
          print('No image selected.');
        }
      }
    });

    try {
      String base64String = await _convertImageToBase64();
      if (kDebugMode) {
        print(base64String);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error: $e");
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkAndRequestPermissions();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _userNameController.dispose();
    _mobileNoController.dispose();
    _emailIdController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _cityController.dispose();
  }

  Future<String> _convertImageToBase64() async {
    List<int> imageBytes = await _image!.readAsBytes();
    String base64Image = base64Encode(imageBytes);
    return base64Image;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Profile',
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(10),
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
                          ? FileImage(
                              _image!) // Use FileImage if _image is not null
                          : (_networkImage.isNotEmpty
                                  ? NetworkImage(
                                      _networkImage) // Use _networkImage if not empty
                                  : const AssetImage(
                                      'assets/images/ic_default_user_icon.png'))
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
                          color: Theme.of(context)
                              .primaryColor // Background color of the camera icon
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
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _userNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _mobileNoController,
                textInputAction: TextInputAction.next,
                //keyboardType: Platform.isAndroid ? TextInputType.number : TextInputType.text,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true, signed: true),
                // Allows numeric input with signs and decimals
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Mobile No',
                  prefixIcon: Icon(Icons.phone_android),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _emailIdController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Email Id',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _addressController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_sharp),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _stateController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'State',
                  prefixIcon: Icon(Icons.location_on_sharp),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              TextFormField(
                enabled: true,
                controller: _cityController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'City',
                  prefixIcon: Icon(Icons.location_on_sharp),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              CustomButton(
                  buttonText: 'Update', onPressed: () {}, isLoading: false)
            ],
          ),
        ),
      ),
      floatingActionButton: Visibility(
        visible: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            FloatingActionButton(
              onPressed: () => _getImage(ImageSource.camera),
              tooltip: 'Take Photo',
              heroTag: 'Take Photo',
              child: const Icon(Icons.camera),
            ),
            const SizedBox(height: 16),
            FloatingActionButton(
              onPressed: () => _getImage(ImageSource.gallery),
              tooltip: 'Choose from Gallery',
              heroTag: 'Choose from Gallery',
              child: const Icon(Icons.image),
            ),
          ],
        ),
      ),
    );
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

  Future<void> _checkAndRequestPermissions() async {
    final List<Permission> permissions = [
      Permission.camera,
      Permission.storage,
      Permission.photos,
    ];

    bool allGranted = true;
    for (Permission permission in permissions) {
      if (!(await permission.isGranted)) {
        allGranted = false;
        break;
      }
    }

    if (!allGranted) {
      await _requestPermissions(permissions);
    }
  }

  Future<void> _requestPermissions(List<Permission> permissions) async {
    bool showRationale = false;
    for (Permission permission in permissions) {
      final status = await permission.status;
      if (!status.isGranted && await permission.shouldShowRequestRationale) {
        showRationale = true;
        break;
      }
    }

    if (showRationale) {
      // Show rationale dialog explaining why permissions are required
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Permissions Required'),
            content: const Text(
                'Please grant the required permissions to continue.'),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await permissions.request();
                  _checkAndRequestPermissions();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } else {
      await permissions.request();
      _checkAndRequestPermissions();
    }
  }
}
