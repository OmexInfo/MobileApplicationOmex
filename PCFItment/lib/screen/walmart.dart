import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:pcfitment/apihandle/app_exceptions.dart';
import 'package:pcfitment/apihandle/dio_client.dart';
import 'package:pcfitment/component/button.dart';
import 'package:pcfitment/component/internet_connection_manager.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/utils/url.dart';
import 'package:pcfitment/widgets/date_format.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';

import '../component/color_confing.dart';

class SubmitToWalmartPage extends StatefulWidget {
  final String toolbarTitle;

  const SubmitToWalmartPage({
    super.key,
    required this.toolbarTitle,
  });

  @override
  State<SubmitToWalmartPage> createState() => _SubmitToWalmartPageState();
}

class _SubmitToWalmartPageState extends State<SubmitToWalmartPage> {
  TextEditingController companyNameController = TextEditingController();
  TextEditingController senderNameController = TextEditingController();
  TextEditingController senderPhoneController = TextEditingController();
  TextEditingController documentTitleController = TextEditingController();
  TextEditingController transferDtController = TextEditingController();
  TextEditingController effectiveDtController = TextEditingController();

  String? isVerified = '';
  String? isCheckAccess;

  bool isGetMyDetailsLoading = false;
  bool isUpdateMyDetailsLoading = false;
  bool _isDisable = false;

  String titleLbl = '';
  String companyNameLbl = '';
  String senderNameLbl = '';
  String senderPhoneLbl = '';
  String documentTitleLbl = '';
  String brandCodeLbl = '';
  String transferDtLbl = '';
  String effectiveDtLbl = '';
  String submitToAmazonBtnLbl = '';

  String walmartGuideTitleLbl = '';
  String walmartGuide1Lbl = '';
  String walmartGuide2Lbl = '';
  String walmartGuide3Lbl = '';

  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';

  String? selectedTransferDate;
  String? selectedEffectiveDate;

  String? brandCode;
  List brandCodeList = [];

  String id = '';
  String brandName = '';
  String createdDate = '';

  bool? internetCheck;
  bool? isDeviceConnected;

  InternetConnectionManager internetConnectionManager = InternetConnectionManager();
  bool? internetConnectionCheck;

  @override
  void initState() {
    super.initState();
    dataLableFetch();
    _checkInternetAndFetch();
  }

  Future<void> _checkInternetAndFetch() async {
    final hasInternet = await Network.isConnected();
    if (mounted) {
      setState(() {
        setState(() {
          internetConnectionCheck = hasInternet;
        });
        if (internetConnectionCheck != null && internetConnectionCheck!) {
          setState(() {
            isGetMyDetailsLoading = true;
          });

          multipleAPICall();
        }
      });
    }
  }

  @override
  void dispose() {
    companyNameController.dispose();
    senderNameController.dispose();
    senderPhoneController.dispose();
    documentTitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
        ),
        body: buildUIContentMain());
  }

  Widget buildUIContentMain() {
    if (internetConnectionCheck == null) {
      return _buildLoadingIndicator();
    } else if (!internetConnectionCheck!) {
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: retryBtnLbl.isNotEmpty ? retryBtnLbl : 'Retry',
        msgText: internetTitleLbl.isNotEmpty ? internetTitleLbl : Constants.networkTitleMsg,
        additionalText: internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg,
        onPressed: () {
          Navigation.pushReplacement(context, SubmitToWalmartPage(toolbarTitle: titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle));
        },
      );
    } else {
      return buildUIContent();
    }
  }

  Widget buildUIContent() {
    return isGetMyDetailsLoading
        ? _buildLoadingIndicator()
        : Visibility(
      visible: isCheckAccess == 'Yes',
      replacement: buildAlertWalmartGuide(),
      child: buildWalmartUI(),
    );
  }

  Widget buildAlertWalmartGuide() {
    return Container(
      width: double.infinity, 
      decoration: BoxDecoration(
        color: Colors.lightBlue[50],
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      margin: const EdgeInsets.all(20.0),
      padding: const EdgeInsets.all(20.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/ic_alert.png',
              width: 100,
              height: 100,
            ),
            const SizedBox(height: 20),
            Text(
              walmartGuideTitleLbl.isNotEmpty ? walmartGuideTitleLbl : 'Walmart Guide',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              walmartGuide1Lbl.isNotEmpty
                  ? walmartGuide1Lbl
                  : 'Before using Walmart submission, please make sure that you have made setup in your Walmart store as per their rules.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              walmartGuide2Lbl.isNotEmpty
                  ? walmartGuide2Lbl
                  : 'If you have any doubt to make setup please take a look at our helpdesk article "Submit Fitments on Walmart".',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              walmartGuide3Lbl.isNotEmpty
                  ? walmartGuide3Lbl
                  : 'Once you\'re done with setup, please contact us at support@partsconnect.us to enable this service.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildWalmartUI() {
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            _buildStyledTextField(
              controller: companyNameController,
              label: companyNameLbl.isNotEmpty ? companyNameLbl : 'Company Name',
              icon: Icons.business_rounded,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _buildStyledTextField(
              controller: senderNameController,
              label: senderNameLbl.isNotEmpty ? senderNameLbl : 'Sender Name',
              icon: Icons.person_rounded,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            _buildStyledTextField(
              controller: senderPhoneController,
              label: senderPhoneLbl.isNotEmpty ? senderPhoneLbl : 'Sender Phone',
              icon: Icons.phone_android_rounded,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
            ),
            const SizedBox(height: 16),
            _buildStyledTextField(
              controller: documentTitleController,
              label: documentTitleLbl.isNotEmpty ? documentTitleLbl : 'Document Title',
              icon: Icons.description_rounded,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 16),
            transferDtFun(),
            const SizedBox(height: 16),
            effectiveDtFun(),
            const SizedBox(height: 16),
            brandCodeFun(),
            const SizedBox(height: 24),
            CustomButton(
              buttonText: submitToAmazonBtnLbl.isNotEmpty ? submitToAmazonBtnLbl : 'Submit To Walmart',
              onPressed: validation,
              isLoading: isUpdateMyDetailsLoading,
              isDisable: _isDisable,
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputAction? textInputAction,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        enabled: enabled,
        controller: controller,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          floatingLabelStyle: TextStyle(
            color: ColorConfing.lightPrimaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorConfing.lightPrimaryColor.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: Icon(
              icon,
              color: ColorConfing.lightPrimaryColor,
              size: 22,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ColorConfing.lightPrimaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  void checkInternetConnection() async {
    isDeviceConnected = await InternetConnectionChecker.instance.hasConnection;
    if (!mounted) return;
    setState(() {
      internetCheck = isDeviceConnected!;
    });

    InternetConnectionChecker.instance.onStatusChange.listen((status) {
      if (status == InternetConnectionStatus.connected) {
        if (!mounted) return;
        setState(() {
          internetCheck = true;
          if (kDebugMode) {
            print(internetCheck);
          }
        });
      } else {
        if (!mounted) return;
        setState(() {
          internetCheck = false;
          if (kDebugMode) {
            print(internetCheck);
          }
        });
      }
    });
  }

  Widget brandCodeFun() {
    Map<String, dynamic>? selectedBrand = brandCodeList.firstWhere(
          (item) => item['Value'] == brandCode,
      orElse: () => null,
    );

    Set<String> uniqueValues = {};

    brandCodeList = brandCodeList.where((item) {
      bool isUnique = uniqueValues.add(item["Value"]);
      return isUnique;
    }).toList();

    isVerified = selectedBrand != null ? selectedBrand['IsBrandVerifiedtxt'] : '';
    brandName = selectedBrand != null ? selectedBrand['Text'] : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          isDense: false,
          labelText: brandCodeLbl.isNotEmpty ? brandCodeLbl : "Brand Code",
          labelStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          floatingLabelStyle: TextStyle(
            color: ColorConfing.lightPrimaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorConfing.lightPrimaryColor.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: const Icon(
              Icons.code_rounded,
              color: ColorConfing.lightPrimaryColor,
              size: 22,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ColorConfing.lightPrimaryColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        icon: Icon(
          Icons.arrow_drop_down_rounded,
          color: Colors.grey.shade600,
        ),
        value: selectedBrand != null ? selectedBrand['Value'] : null,
        onChanged: (String? newValue) {
          setState(() {
            if (mounted) brandCode = newValue;
          });
        },
        items: brandCodeList.map((map) {
          return DropdownMenuItem<String>(
            value: map["Value"],
            child: Text(map["Text"]),
          );
        }).toList(),
      ),
    );
  }

  Widget transferDtFun() {
    return GestureDetector(
      onTap: () async {
        FocusScope.of(context).unfocus();
        previousDateDisable(context, transferDtController);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextFormField(
          enabled: false,
          controller: transferDtController,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: transferDtLbl.isNotEmpty ? transferDtLbl : 'Transfer Date',
            labelStyle: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: TextStyle(
              color: ColorConfing.lightPrimaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ColorConfing.lightPrimaryColor.withOpacity(0.08),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: ColorConfing.lightPrimaryColor,
                size: 20,
              ),
            ),
            suffixIcon: Icon(
              Icons.arrow_drop_down_rounded,
              color: Colors.grey.shade600,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget effectiveDtFun() {
    return GestureDetector(
      onTap: () async {
        FocusScope.of(context).unfocus();
        previousDateDisable(context, effectiveDtController);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextFormField(
          enabled: false,
          controller: effectiveDtController,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            labelText: effectiveDtLbl.isNotEmpty ? effectiveDtLbl : 'Effective Date',
            labelStyle: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: TextStyle(
              color: ColorConfing.lightPrimaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ColorConfing.lightPrimaryColor.withOpacity(0.08),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: ColorConfing.lightPrimaryColor,
                size: 20,
              ),
            ),
            suffixIcon: Icon(
              Icons.arrow_drop_down_rounded,
              color: Colors.grey.shade600,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }

  // Widget buildButtonBasedOnVerification() {
  //   return Visibility(
  //     visible: isVerified == 'Yes',
  //     replacement: CustomButton(
  //       buttonText: submitToAmazonVerBtnLbl.isNotEmpty ? submitToAmazonVerBtnLbl : 'Amazon Verification',
  //       onPressed: validation,
  //       isLoading: isUpdateMyDetailsLoading,
  //       isDisable: _isDisable,
  //     ),
  //     child: CustomButton(
  //       buttonText: submitToAmazonBtnLbl.isNotEmpty ? submitToAmazonBtnLbl : 'Submit To Amazon',
  //       onPressed: validation,
  //       isLoading: isUpdateMyDetailsLoading,
  //       isDisable: _isDisable,
  //     ),
  //   );
  // }

  void validation() {
    try {
      if (companyNameController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter company name.");
      } else if (senderNameController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter sender name.");
      } else if (senderPhoneController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter sender phone.");
      } else if (documentTitleController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter document title.");
      } else if (brandCode!.isEmpty) {
        snackBarErrorMsg(context, "Please select brand code.");
      } else if (transferDtController.text.isEmpty) {
        snackBarErrorMsg(context, "Please select transfer date.");
      } else if (effectiveDtController.text.isEmpty) {
        snackBarErrorMsg(context, "Please select effective date.");
      } else {
        setState(() {
          isUpdateMyDetailsLoading = true;
          _isDisable = true;
        });

        updateSubmitToWalmartAPICall();
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  void multipleAPICall() async {
    if (await Network.isConnected()) {
      getSubmitToWalmartAPICall();
      brandCodeWalmartAPICall();
    } else {
      setState(() {
        isGetMyDetailsLoading = false;
      });
    }
  }

  Future<void> brandCodeWalmartAPICall() async {
    Map<String, dynamic> param = {
      'tenantID': PreferenceUtils.getLoginUserId(),
    };

    DioClient().getQueryParam(brandWalmartUrl, queryParams: param).then((value) {
      if (value['StatusCode'] == 200) {
        setState(() {
          brandCodeList.addAll(value['data']);
        });
      } else {
        snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
      }
    }).catchError((error) {
      handleError(error);
    });
  }

  Future<void> dataLableFetch() async {
    companyNameLbl = await LanguageChange().strTranslatedValue('Company Name');
    senderNameLbl = await LanguageChange().strTranslatedValue('Sender Name');
    senderPhoneLbl = await LanguageChange().strTranslatedValue('Sender Phone');
    documentTitleLbl = await LanguageChange().strTranslatedValue('Document Title');
    brandCodeLbl = await LanguageChange().strTranslatedValue('Brand Code');
    transferDtLbl = await LanguageChange().strTranslatedValue('Transfer Date');
    effectiveDtLbl = await LanguageChange().strTranslatedValue('Effective Date');

    submitToAmazonBtnLbl = await LanguageChange().strTranslatedValue('Submit To Walmart');

    walmartGuideTitleLbl = await LanguageChange().strTranslatedValue('Walmart Guide');
    walmartGuide1Lbl = await LanguageChange().strTranslatedValue('Walmart Guide Header');
    walmartGuide2Lbl = await LanguageChange().strTranslatedValue('Walmart Guide SubHeader');
    walmartGuide3Lbl = await LanguageChange().strTranslatedValue('Walmart Guide Body');

    internetTitleLbl = await LanguageChange().strTranslatedValue('Internet Title');
    internetMsgLbl = await LanguageChange().strTranslatedValue('Internet Message');
    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry');

    setState(() {});
  }

  Future<void> getSubmitToWalmartAPICall() async {
    setState(() {
      isGetMyDetailsLoading = true;
    });

    Map<String, dynamic> param = {
      'tenantID': PreferenceUtils.getLoginUserId(),
    };

    DioClient().getQueryParam(getSubmitToWalmartUrl, queryParams: param).then((value) {
      if (value['StatusCode'] == 200) {
        setState(() {
          isGetMyDetailsLoading = false;

          id = value['data']['headerid'];
          companyNameController.text = value['data']['company'];
          senderNameController.text = value['data']['sendername'];
          senderPhoneController.text = value['data']['senderphone'];
          documentTitleController.text = value['data']['documenttitle'];
          transferDtController.text = value['data']['transferdate'];
          brandCode = value['data']['brandaaiaid'];
          effectiveDtController.text = value['data']['effectivedate'];
          createdDate = '';
          isVerified = value['data']['IsBrandVerifiedtxt'];
          brandName = value['data']['BrandName'];
          isCheckAccess = value['data']['IsWalmartLogin'];
        });
      } else {
        setState(() {
          isGetMyDetailsLoading = false;
        });
        snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
      }
    }).catchError((error) {
      setState(() {
        isGetMyDetailsLoading = false;
      });
      handleError(error);
    });
  }

  void updateSubmitToWalmartAPICall() async {
    if (await Network.isConnected()) {
      if (mounted) FocusScope.of(context).unfocus();

      Map<String, dynamic> param = {
        'headerid': id,
        'company': companyNameController.text,
        'sendername': senderNameController.text,
        'senderphone': senderPhoneController.text,
        'transferdate': transferDtController.text,
        'brandaaiaid': brandCode,
        'documenttitle': documentTitleController.text,
        'effectivedate': effectiveDtController.text,
        'tenantID': PreferenceUtils.getLoginUserId(),
        'createddate': createdDate,
        'IsBrandVerifiedtxt': isVerified,
        'BrandName': brandName,
        'IsWalmartLogin': isCheckAccess,
      };

      DioClient().post(updateSubmitToWalmartUrl, param).then((value) {
        if (value['StatusCode'] == 200 && value['Status'] == 'OK') {
          setState(() {
            isUpdateMyDetailsLoading = false;
            _isDisable = false;
          });

          snackBarSuccessMsg(context, value['Message']);
          getSubmitToWalmartAPICall();
        } else {
          setState(() {
            isUpdateMyDetailsLoading = false;
            _isDisable = false;
          });
          snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
        }
      }).catchError((error) {
        setState(() {
          isUpdateMyDetailsLoading = false;
          _isDisable = false;
        });
        handleError(error);
      });
    } else {
      setState(() {
        isUpdateMyDetailsLoading = false;
        _isDisable = false;
      });
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void handleError(AppException error) {
    if (error is BadRequestException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is TimeOutException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is FetchDataException) {
      var message = error.message;
      snackBarErrorMsg(context, message!);
    } else if (error is ApiNotRespondingException) {
      snackBarErrorMsg(context, 'Oops! It took longer to respond.');
    } else if (error is UnAuthorizedException) {
      snackBarErrorMsg(context, 'Unauthorized request.');
    } else if (error is SocketException) {
      var message = error.message;
      snackBarErrorMsg(context, 'Socket error occurred: $message');
    } else {
      snackBarErrorMsg(context, 'Unexpected error occurred.');
    }
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(ColorConfing.lightPrimaryColor),
        strokeWidth: 3,
      ),
    );
  }
}