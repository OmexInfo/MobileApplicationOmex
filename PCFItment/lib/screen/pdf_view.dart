import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pcfitment/component/internet_connection_manager.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

class PDFViewPage extends StatefulWidget {
  final String toolbarTitle;
  final String url;

  const PDFViewPage({super.key, required this.toolbarTitle, required this.url});

  @override
  State<PDFViewPage> createState() => _PDFViewPageState();
}

class _PDFViewPageState extends State<PDFViewPage> with WidgetsBindingObserver {
  String titleLbl = '';
  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';

  InternetConnectionManager internetConnectionManager =
      InternetConnectionManager();
  bool? internetConnectionCheck;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dataLableFetch();

    internetConnectionManager.checkInternetConnection(() {
      if (mounted) {
        setState(() {
          internetConnectionCheck = internetConnectionManager.internetCheck;
          if (internetConnectionCheck != null && internetConnectionCheck!) {
            SfPdfViewer.network(
              widget.url,
              enableDoubleTapZooming: true,
              //enableAnnotationToolbar: true,
              canShowScrollHead: true,
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              /*try {
                if (!await launchUrl(Uri.parse(widget.url))) {
                  throw Exception('Could not launch $widget.url');
                }
              } catch (e) {
                if (kDebugMode) {
                  print('Error: $e');
                }
              }*/

              launchUrl(Uri.parse(widget.url)).then((success) {
                if (!success) {
                  throw Exception('Could not launch ${widget.url}');
                }
              }).catchError((e) {
                if (kDebugMode) {
                  print('Error: $e');
                }
              });

              /*final directory = await getExternalStorageDirectory();
              final externalDirPath = directory?.path;

              await FlutterDownloader.enqueue(
                url: widget.url,
                savedDir: externalDirPath.toString(),
                saveInPublicStorage: true,
                showNotification: true,
                openFileFromNotification: true,
              );*/

              /*if (Platform.isAndroid) {
                try {
                  final directory = await getExternalStorageDirectory();
                  final externalDirPath = directory?.path;

                  await FlutterDownloader.enqueue(
                    url: widget.url,
                    savedDir: externalDirPath.toString(),
                    saveInPublicStorage: true,
                    showNotification: true,
                    openFileFromNotification: true,
                  );
                } catch (e) {
                  if (mounted) {
                    snackBarErrorMsg(context, e.toString());
                  }
                }
              } else {
                String? externalDirPath = await _getDownloadDirectoryIos();
                if (externalDirPath != null) {
                  try {
                    await FlutterDownloader.enqueue(
                      url: widget.url,
                      savedDir: externalDirPath,
                      showNotification: true,
                      openFileFromNotification: true,
                    );
                  } catch (error) {
                    if (mounted) {
                      snackBarErrorMsg(
                          context, "Error downloading file: $error");
                    }
                  }
                } else {
                  if (mounted) {
                    snackBarErrorMsg(context,
                        "Handle the scenario where external directory is not available");
                  }
                }
              }*/
            },
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      /*body: SfPdfViewer.network(
        widget.url,
        enableDoubleTapZooming: true,
        //enableAnnotationToolbar: true,
        canShowScrollHead: true,
      ),*/
      body: buildUIContent(),
    );
  }

  Widget buildUIContent() {
    if (internetConnectionCheck == null) {
      // Loading indicator while checking internet connection
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          strokeWidth: 3,
        ),
      );
    } else if (!internetConnectionCheck!) {
      // Show the no internet widget if there is no internet connection
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: retryBtnLbl.isNotEmpty ? retryBtnLbl : 'Retry',
        msgText: internetTitleLbl.isNotEmpty
            ? internetTitleLbl
            : Constants.networkTitleMsg,
        additionalText:
            internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg,
        onPressed: () {
          Navigation.pushReplacement(
              context,
              PDFViewPage(
                toolbarTitle: widget.toolbarTitle,
                url: widget.url,
              ));
        },
      );
    } else {
      // If there is internet, show the main content
      return SfPdfViewer.network(
        widget.url,
        enableDoubleTapZooming: true,
        //enableAnnotationToolbar: true,
        canShowScrollHead: true,
      );
    }
  }

  // ignore: unused_element
  Future<String?> _getDownloadDirectoryIos() async {
    try {
      Directory? directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } catch (error) {
      return null;
    }
  }

  Future<void> dataLableFetch() async {
    internetTitleLbl =
        await LanguageChange().strTranslatedValue('Internet Title');
    internetMsgLbl =
        await LanguageChange().strTranslatedValue('Internet Message');
    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry');

    setState(() {});
  }
}
