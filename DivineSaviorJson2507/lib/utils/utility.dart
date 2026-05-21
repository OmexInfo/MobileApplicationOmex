import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:divine_savior_2507/widget/widget/custom_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

Future<String?> getUniqueId() async {
  var deviceInfo = DeviceInfoPlugin();
  if (Platform.isIOS) {
    var iosDeviceInfo = await deviceInfo.iosInfo;
    return iosDeviceInfo.identifierForVendor;
  } else if (Platform.isAndroid) {
    return const AndroidId().getId();
  }
  return null;
}

void printDataE(String title, Object message) {
  final logger = Logger();
  if (kDebugMode) {
    logger.e(title, message);
  }
}

void printE(String? title) {
  final logger = Logger();
  if (kDebugMode) {
    // logger.e(title);
    print(title);
  }
}

void printDataW(String title, Object message) {
  final logger = Logger();
  if (kDebugMode) {
    logger.w(title, message);
  }
}

void printDataD(String title, Object message) {
  final logger = Logger();
  if (kDebugMode) {
    logger.d(title, message);
  }
}

void printDataI(String title, Object message) {
  final logger = Logger();
  if (kDebugMode) {
    logger.i(title, message);
  }
}

void printDataReqResp(String title, Object req, Object res) {
  final logger = Logger();
  logger.e(title, ["Request:\n", req, "\n\n Response\n", res]);
}

extension ColorOpacity on Color {
  Color withCustomOpacity(double opacity) {
    return withOpacity(opacity);
  }
}

void handleErrorResponse(int code, {String msg = ""}) {
  if (code == 204) {
  } else {
    CustomSnackBarHelper.showGetXCustomSnackBar(message: msg);
  }
}

void showNetworkError() {
  CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
}

String getMessageForStatusCode(int statusCode) {
  switch (statusCode) {
    case 0:
      return Constants.pleaseMsg;
    case 204:
      return Constants.noDataMsg;
    case 400:
      return Constants.requestTimeOutMsg;
    case 401:
      return Constants.unauthorizedMsg;
    case 408:
      return Constants.requestTimeOutMsg;
    case 500:
      return Constants.serverErrorMsg;
    case 504:
      return Constants.timeOutMsg;
    default:
      return Constants.somethingWrongMsg;
  }
}

Widget buildImage(String path) {
  if (path.startsWith("http")) {
    return Image.network(
      path,
      fit: BoxFit.fill,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const Center(child: Icon(Icons.broken_image, size: 80, color: Colors.grey));
      },
    );
  } else {
    return Image.file(
      File(path),
      fit: BoxFit.fill,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset('assets/images/no_image.png', width: 80, fit: BoxFit.fill);
      },
    );
  }
}

Future<List<String>> downloadImagesFromList(List<dynamic> data, String key) async {
  List<String> localPaths = [];
  try {
    final dir = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${dir.path}/images');

    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    Dio dio = Dio();

    for (var item in data) {
      final imageUrls = (item[key] ?? "").toString().split('|');
      List<String> replacedPaths = [];

      for (var imageUrl in imageUrls) {
        if (imageUrl.isNotEmpty) {
          final fileName = imageUrl.split('/').last;
          final savePath = '${imageDir.path}/$fileName';

          final file = File(savePath);

          if (await file.exists()) {
            replacedPaths.add(savePath);
            continue;
          }

          final tempPath = '${imageDir.path}/temp_$fileName';
          await dio.download(imageUrl, tempPath);
          final compressedFile = await FlutterImageCompress.compressAndGetFile(tempPath, savePath, quality: 60);

          if (compressedFile != null) {
            printE("Downloaded & Compressed: ${compressedFile.path}");
            replacedPaths.add(compressedFile.path);
          }

          final tempFile = File(tempPath);
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        }
      }

      item[key] = replacedPaths.join('|');
      localPaths.addAll(replacedPaths);
    }
  } catch (e) {
    printE("Error downloading images: $e");
  }
  return localPaths;
}

Future<String?> downloadImage(String imageUrl) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final imageDir = Directory('${dir.path}/images');

    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    final fileName = imageUrl.split('/').last;
    final savePath = '${imageDir.path}/$fileName';

    Dio dio = Dio();
    if (!File(savePath).existsSync()) {
      await dio.download(imageUrl, savePath);
      printE("Downloaded: $savePath");
    } else {
      printE("Already exists: $savePath");
    }

    return savePath;
  } catch (e) {
    printE("Error downloading image: $e");
    return null;
  }
}

Future<String> getFilePath(String filename) async {
  final directory = await getApplicationDocumentsDirectory();
  final folderPath = '${directory.path}/api_data';
  final productFolderPath = '$folderPath/$filename';

  return productFolderPath;
}

Future<void> deleteAllDownloadedJson() async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final jsonDir = Directory('${dir.path}/api_data'); // assuming you saved inside "json" folder

    if (await jsonDir.exists()) {
      await jsonDir.delete(recursive: true);
      printE("✅ All downloaded JSON files deleted.");
    } else {
      printE("⚠️ No JSON folder found.");
    }
  } catch (e) {
    printE("❌ Error deleting JSON files: $e");
  }
}


