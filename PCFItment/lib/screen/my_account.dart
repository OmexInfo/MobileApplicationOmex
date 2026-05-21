import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:pcfitment/api/my_account_api.dart';
import 'package:pcfitment/component/button.dart';
import 'package:pcfitment/component/internet_connection_manager.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/screen/pdf_view.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';

import '../component/color_confing.dart';
import '../l10n/app_localizations.dart';

class MyAccountPage extends StatefulWidget {
  const MyAccountPage({super.key});

  @override
  State<MyAccountPage> createState() => _MyAccountPageState();
}

class _MyAccountPageState extends State<MyAccountPage> with SingleTickerProviderStateMixin {
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneNoController = TextEditingController();
  TextEditingController weChatIdController = TextEditingController();

  TextEditingController passwordTabEmailController = TextEditingController();
  TextEditingController passwordTabCaptchaController = TextEditingController();
  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  List<dynamic> partsList = [];
  int currentPage = 1;
  int totalPages = 0;

  bool isLoading = false;
  final ScrollController _scrollController = ScrollController();

  late TabController _tabController;

  //final _configFormKey = GlobalKey<FormState>();
  //final _localCaptchaController = LocalCaptchaController();

  bool isOldObscured = true;
  bool isNewObscured = true;
  bool isConfirmObscured = true;

  bool isGetMyDetailsLoading = false;
  bool isUpdateMyDetailsLoading = false;
  bool _isDisable = false;
  bool isResetPasswordLoading = false;

  String myAccountLbl = '';
  String personLbl = '';
  String personFirstNameLbl = '';
  String personLastNameLbl = '';
  String personEmailLbl = '';
  String personPhoneNoLbl = '';
  String personWeChatIdLbl = '';
  String personUpdateInfoBtnLbl = '';
  String passwordLbl = '';
  String oldPasswordLbl = '';
  String newPasswordLbl = '';
  String confirmPasswordLbl = '';
  String resetPasswordLbl = '';
  String billingHistoryLbl = '';
  String billingDtLbl = '';
  String billingYourPlanLbl = '';

  String invoiceLbl = '';
  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';
  InternetConnectionManager internetConnectionManager = InternetConnectionManager();
  bool? internetConnectionCheck;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(handleTabSelection);

    emailController.text = PreferenceUtils.getLoginEmail();

    dataLableFetch();

    _checkInternetAndFetch();

    /*setState(() {
      isGetMyDetailsLoading = true;
    });

    getUserDetailsAPICall();*/

    //fetchData();
    _scrollController.addListener(scrollListener);
  }

  Future<void> _checkInternetAndFetch() async {
    final hasInternet = await Network.isConnected();
    if (mounted) {
      setState(() {
        internetConnectionCheck = hasInternet;
      });
      if (internetConnectionCheck != null && internetConnectionCheck!) {
        setState(() {
          isGetMyDetailsLoading = true;
        });
        getUserDetailsAPICall();
        partsList.clear();
        fetchData();
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    //_localCaptchaController.dispose();

    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneNoController.dispose();
    weChatIdController.dispose();

    passwordTabEmailController.dispose();
    passwordTabCaptchaController.dispose();

    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    _scrollController.removeListener(scrollListener);
    _scrollController.dispose();

    //_emailFocusNode.dispose();
    //_captchaFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        //backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: TabBar(
              isScrollable: true,
              controller: _tabController,
              tabs: TabValues.getTabs(context, personLbl, passwordLbl, billingHistoryLbl),
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          title: Text(myAccountLbl.isNotEmpty ? myAccountLbl : AppLocalizations.of(context)!.myAcToolbarTitle,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
        ),
        body: buildUIContent());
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
        msgText: internetTitleLbl.isNotEmpty ? internetTitleLbl : Constants.networkTitleMsg,
        additionalText: internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg,
        onPressed: () {
          Navigation.pushReplacement(context, const MyAccountPage());
        },
      );
    } else {
      return TabBarView(
        //physics: const NeverScrollableScrollPhysics(),
        controller: _tabController,
        children: [
          buildFirstTabContent(),
          buildSecondTabContentChange(),
          buildBillingTabContent(partsList),
        ],
      );
    }
  }

  Widget buildFirstTabContent() {
    return isGetMyDetailsLoading
        ? Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25), // Make it rounded
            ),
            child: const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ColorConfing.lightPrimaryColor), // Use your correct color
              strokeWidth: 3, // Adjust thickness of the progress bar
            ),
          )
        : SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. First Name Field (Styled)
                  _buildStyledTextField(
                    controller: firstNameController,
                    label: personFirstNameLbl.isNotEmpty ? personFirstNameLbl : AppLocalizations.of(context)!.myAcPersonTabFirstName,
                    icon: Icons.person_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),
                  // 2. Last Name Field (Styled)
                  _buildStyledTextField(
                    controller: lastNameController,
                    label: personLastNameLbl.isNotEmpty ? personLastNameLbl : AppLocalizations.of(context)!.myAcPersonTabLastName,
                    icon: Icons.person_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),
                  // 3. Email Field (Styled and Disabled)
                  _buildStyledTextField(
                    enabled: false,
                    controller: emailController,
                    label: personEmailLbl.isNotEmpty ? personEmailLbl : AppLocalizations.of(context)!.myAcPersonTabEmail,
                    icon: Icons.email_rounded,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 20),
                  // 4. Phone No Field (Styled)
                  _buildStyledTextField(
                    controller: phoneNoController,
                    label: personPhoneNoLbl.isNotEmpty ? personPhoneNoLbl : AppLocalizations.of(context)!.myAcPersonTabPhoneNo,
                    icon: Icons.phone_android_rounded,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 5. WeChat ID Field (Styled)
                  _buildStyledTextField(
                    controller: weChatIdController,
                    label: personWeChatIdLbl.isNotEmpty ? personWeChatIdLbl : AppLocalizations.of(context)!.myAcPersonTabWeChatId,
                    icon: Icons.chat_bubble_rounded,
                    textInputAction: TextInputAction.done,
                    keyboardType: Platform.isAndroid ? TextInputType.text : TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    buttonText: personUpdateInfoBtnLbl.isNotEmpty ? personUpdateInfoBtnLbl : AppLocalizations.of(context)!.myAcPersonTabBtnUpdateInfo,
                    onPressed: validationPersonTab,
                    isLoading: isUpdateMyDetailsLoading,
                    isDisable: _isDisable,
                  ),
                ],
              ),
            ),
          );
  }

  Widget buildSecondTabContentChange() {
    return SizedBox(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 1. Old Password Field (Styled with Toggle)
              _buildStyledTextField(
                controller: oldPasswordController,
                label: oldPasswordLbl.isNotEmpty ? oldPasswordLbl : AppLocalizations.of(context)!.myAcPasswordOld,
                icon: Icons.lock_rounded,
                textInputAction: TextInputAction.next,
                isPassword: true,
                isObscured: isOldObscured,
                // Use the state variable
                toggleVisibility: oldToggleObscured, // Use the existing toggle function
              ),
              const SizedBox(height: 20),
              // 2. New Password Field (Styled with Toggle)
              _buildStyledTextField(
                controller: newPasswordController,
                label: newPasswordLbl.isNotEmpty ? newPasswordLbl : AppLocalizations.of(context)!.myAcPasswordNew,
                icon: Icons.lock_rounded,
                textInputAction: TextInputAction.next,
                isPassword: true,
                isObscured: isNewObscured,
                // Use the state variable
                toggleVisibility: newToggleObscured, // Use the existing toggle function
              ),
              const SizedBox(height: 20),
              // 3. Confirm Password Field (Styled with Toggle)
              _buildStyledTextField(
                controller: confirmPasswordController,
                label: confirmPasswordLbl.isNotEmpty ? confirmPasswordLbl : AppLocalizations.of(context)!.myAcPasswordConfirm,
                icon: Icons.lock_rounded,
                textInputAction: TextInputAction.done,
                isPassword: true,
                isObscured: isConfirmObscured,
                // Use the state variable
                toggleVisibility: confirmToggleObscured, // Use the existing toggle function
              ),
              const SizedBox(height: 20),
              CustomButton(
                buttonText: resetPasswordLbl.isNotEmpty ? resetPasswordLbl : AppLocalizations.of(context)!.myAcPasswordBtnRP,
                onPressed: validationResetPasswordTab,
                isLoading: isResetPasswordLoading,
                isDisable: _isDisable,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBillingTabContent(List<dynamic> fitmentsData) {
    return Column(
      //mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (fitmentsData.isNotEmpty)
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade500, width: 0.5),
              ),
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: fitmentsData.length,
                itemBuilder: (context, index) {
                  if (index < fitmentsData.length) {
                    final part = fitmentsData[index];
                    return buildFifthCardTabContent(context, part['ActiveDate'], part['PlanName'], part['Amount'], part['StripeInvoiceId'], index);
                  } else {
                    // Handle the case when the index is out of bounds
                    return const SizedBox(); // or any other placeholder widget
                  }
                },
              ),
            ),
          ),
        if (isLoading)
          Container(
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16.0),
            child: const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(ColorConfing.lightPrimaryColor), // Use your correct color
              strokeWidth: 3, // Adjust thickness of the progress bar
            ),
          ),
      ],
    );
  }

  Widget buildFifthCardTabContent(
    BuildContext context,
    String date,
    String plan,
    String amount,
    String path,
    int index,
  ) {
    Widget _buildLabeledRow({
      required String label,
      required String value,
      double labelWidthFraction = 0.25,
    }) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * labelWidthFraction,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500, // Slight emphasis on labels
                  ),
            ),
          ),
          Text(':-  ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500, // Slight emphasis on labels
                  )),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      );
    }

    // Determine labels with fallback to localization
    final String billingDateLabel = billingDtLbl.isNotEmpty ? billingDtLbl : AppLocalizations.of(context)!.myAcBHBillingDt;
    final String billingPlanLabel = billingYourPlanLbl.isNotEmpty ? billingYourPlanLbl : AppLocalizations.of(context)!.myAcBHBillingYourPlan;

    return Material(
      // Ensures Material ancestor for InkWell ripple
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (path.isNotEmpty) {
            getDownloadInvoiceAPICall(path);
          } else {
            snackBarErrorMsg(context, 'Invoice is not available');
          }
        },
        borderRadius: BorderRadius.circular(8), // Slightly increased for modern feel
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade500, width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3), // Softer shadow opacity for subtlety
                spreadRadius: 0, // Remove spread for cleaner shadow
                blurRadius: 8, // Slightly more blur for depth
                offset: const Offset(0, 2), // Subtle offset
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date row
              _buildLabeledRow(
                label: billingDateLabel,
                value: date,
              ),
              // Subtle divider (uncommented and styled for better UX; using Divider instead of custom Container)
              const Divider(
                thickness: 0.5,
                color: Colors.grey, // Neutral color instead of red for professionalism
                height: 16, // Adds vertical space
              ),
              // Plan row
              _buildLabeledRow(
                label: billingPlanLabel,
                value: plan,
              ),
              // Optional: Amount row if needed in future (commented out for now)
              // _buildLabeledRow(
              //   label: 'Amount', // Customize label
              //   value: amount,
              // ),
              const SizedBox(height: 8), // Bottom spacing for completeness
            ],
          ),
        ),
      ),
    );
  }

  // Widget buildFifthCardTabContent(
  //     String date, String plan, String amount, String path, int index) {
  //   return SingleChildScrollView(
  //     child: GestureDetector(
  //       onTap: () {
  //         if (path.isNotEmpty) {
  //           getDownloadInvoiceAPICall(path);
  //         } else {
  //           snackBarErrorMsg(context, 'Invoice is not available');
  //         }
  //       },
  //       child: Container(
  //         //color: Theme.of(context).cardColor,
  //         margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
  //         decoration: BoxDecoration(
  //           color: Theme.of(context).cardColor,
  //           borderRadius: BorderRadius.circular(5),
  //           // Adjust the value for desired roundness
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.grey.withOpacity(0.5), // Shadow color
  //               spreadRadius: 2, // Spread radius
  //               blurRadius: 5, // Blur radius
  //               offset: const Offset(0, 3), // Offset to bottom-right
  //             ),
  //           ],
  //         ),
  //         child: Container(
  //           padding: const EdgeInsets.all(5),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Row(
  //                 children: [
  //                   SizedBox(
  //                     width: MediaQuery.of(context).size.width * 0.2,
  //                     child: Text(
  //                       billingDtLbl.isNotEmpty
  //                           ? billingDtLbl
  //                           : AppLocalizations.of(context)!.myAcBHBillingDt,
  //                     ),
  //                   ),
  //                   const Text(
  //                     ' : ',
  //                   ),
  //                   Expanded(
  //                     child: Text(
  //                       date,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               /*const Divider(
  //                 thickness: 0.25,
  //                 color: Colors.red,
  //               ),*/
  //               const SizedBox(
  //                 height: 10,
  //               ),
  //               Visibility(
  //                 visible: false,
  //                 child: Container(
  //                   height: 0.25,
  //                   width: double.infinity,
  //                   margin: const EdgeInsets.symmetric(vertical: 5),
  //                   color: Colors.red, // Replace with your desired color
  //                 ),
  //               ),
  //               Row(
  //                 children: [
  //                   SizedBox(
  //                     width: MediaQuery.of(context).size.width * 0.2,
  //                     child: Text(
  //                       billingYourPlanLbl.isNotEmpty
  //                           ? billingYourPlanLbl
  //                           : AppLocalizations.of(context)!
  //                               .myAcBHBillingYourPlan,
  //                     ),
  //                   ),
  //                   const Text(
  //                     ' : ',
  //                   ),
  //                   Expanded(
  //                     child: Text(
  //                       plan,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               /*const Divider(
  //                 thickness: 0.25,
  //                 color: Colors.red,
  //               ),*/
  //               Visibility(
  //                 visible: false,
  //                 child: Container(
  //                   height: 0.25,
  //                   width: double.infinity,
  //                   margin: const EdgeInsets.symmetric(vertical: 5),
  //                   color: Colors.red, // Replace with your desired color
  //                 ),
  //               ),
  //               Visibility(
  //                 visible: false,
  //                 child: Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceAround,
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //                     IconButton(
  //                       onPressed: () {},
  //                       icon: const Icon(Icons.share),
  //                     ),
  //                     IconButton(
  //                       onPressed: () {},
  //                       icon: const Icon(Icons.download),
  //                     ),
  //                     IconButton(
  //                       onPressed: () {},
  //                       icon: const Icon(Icons.visibility),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Future<void> dataLableFetch() async {
    myAccountLbl = await LanguageChange().strTranslatedValue('My Account');

    personLbl = await LanguageChange().strTranslatedValue('Person');
    personFirstNameLbl = await LanguageChange().strTranslatedValue('First Name');
    personLastNameLbl = await LanguageChange().strTranslatedValue('Last Name');
    personEmailLbl = await LanguageChange().strTranslatedValue('Email');
    personPhoneNoLbl = await LanguageChange().strTranslatedValue('Phone No');
    personWeChatIdLbl = await LanguageChange().strTranslatedValue('WeChat ID');
    personUpdateInfoBtnLbl = await LanguageChange().strTranslatedValue('Update Info');

    //passwordLbl = await LanguageChange().strTranslatedValue('Password');
    passwordLbl = await LanguageChange().strTranslatedValue('Reset Password');
    oldPasswordLbl = await LanguageChange().strTranslatedValue('Old Password');
    newPasswordLbl = await LanguageChange().strTranslatedValue('New Password');
    confirmPasswordLbl = await LanguageChange().strTranslatedValue('Confirm Password');
    resetPasswordLbl = await LanguageChange().strTranslatedValue('Reset Password');

    billingHistoryLbl = await LanguageChange().strTranslatedValue('Billing History');
    billingDtLbl = await LanguageChange().strTranslatedValue('Billing Date');
    billingYourPlanLbl = await LanguageChange().strTranslatedValue('Your Plan');
    invoiceLbl = await LanguageChange().strTranslatedValue('Invoice');

    internetTitleLbl = await LanguageChange().strTranslatedValue('Internet Title');
    internetMsgLbl = await LanguageChange().strTranslatedValue('Internet Message');
    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry');

    setState(() {});
  }

  void oldToggleObscured() {
    setState(() {
      isOldObscured = !isOldObscured;
    });
  }

  void newToggleObscured() {
    setState(() {
      isNewObscured = !isNewObscured;
    });
  }

  void confirmToggleObscured() {
    setState(() {
      isConfirmObscured = !isConfirmObscured;
    });
  }

  void validationPersonTab() {
    try {
      if (firstNameController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter first name.");
      } else if (lastNameController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter last name.");
      } else if (emailController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter email address.");
      } else if (phoneNoController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter phone no.");
      } else if (phoneNoController.text.length < 10) {
        snackBarErrorMsg(context, "Please enter valid phone no.");
      } else if (weChatIdController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter we chant id.");
      } else {
        setState(() {
          isUpdateMyDetailsLoading = true;
          _isDisable = true;
        });

        updateUserDetailsAPICall();
      }
    } catch (e) {
      //print(e);
      snackBarErrorMsg(context, e.toString());
    }
  }

  void validationResetPasswordTab() async {
    try {
      if (oldPasswordController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter old password.");
      } else if (newPasswordController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter new password.");
      } else if (confirmPasswordController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter confirm password.");
      } else if (newPasswordController.text != confirmPasswordController.text) {
        snackBarErrorMsg(context, "Confirm Password' And New Password Do Not Match...");
      } else {
        setState(() {
          isResetPasswordLoading = true;
          _isDisable = true;
        });

        resetPasswordAPICall();
      }
    } catch (e) {
      //print(e);
      snackBarErrorMsg(context, e.toString());
    }
  }

  void scrollListener() {
    if (_scrollController.offset >= _scrollController.position.maxScrollExtent && !_scrollController.position.outOfRange) {
      loadMoreData();
    }
  }

  void getUserDetailsAPICall() async {
    if (await Network.isConnected()) {
      if (mounted) {
        await MyAccountAPI.personTabDetailsAPICall(context).then((value) {
          if (value['StatusCode'] == 200) {
            //fetchUserDetailsFromAPI(
            //    value['data']['FirstName'], value['data']['LastName'],
            //    value['data']['Email'], value['data']['Phone'],
            //    value['data']['WeChatID']);

            setState(() {
              firstNameController.text = value['data']['FirstName'];
              lastNameController.text = value['data']['LastName'];
              //emailController.text = value['data']['Email'];
              phoneNoController.text = value['data']['Phone'];
              weChatIdController.text = value['data']['WeChatID'];

              isGetMyDetailsLoading = false;
            });

            //snackBarSuccessMsg(context, value['Message']);
          } else {
            setState(() {
              isGetMyDetailsLoading = false;
            });

            snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
          }
        });
      }
    } else {
      setState(() {
        isGetMyDetailsLoading = false;
      });
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void fetchUserDetailsFromAPI(String firstName, String lastName, String email, String phone, String weChatId) {
    Future.delayed(const Duration(seconds: 2), () {
      Map<String, dynamic> userDetails = {'firstName': firstName, 'lastName': lastName, 'email': email, 'phoneNo': phone, 'weChatId': weChatId};

      firstNameController.text = userDetails['firstName'];
      lastNameController.text = userDetails['lastName'];
      //emailController.text = userDetails['email'];
      phoneNoController.text = userDetails['phoneNo'];
      weChatIdController.text = userDetails['weChatId'];

      isGetMyDetailsLoading = false;
    });
  }

  void updateUserDetailsAPICall() async {
    if (await Network.isConnected()) {
      if (mounted) FocusScope.of(context).unfocus();
      if (mounted) {
        MyAccountAPI.updatePersonTabDetailsAPICall(context, PreferenceUtils.getLoginUserId(), firstNameController.text, lastNameController.text,
                phoneNoController.text, weChatIdController.text)
            .then((value) {
          if (value['StatusCode'] == 200) {
            snackBarSuccessMsg(context, value['Message']);
            getUserDetailsAPICall();

            setState(() {
              isUpdateMyDetailsLoading = false;
              _isDisable = false;
            });
          } else {
            setState(() {
              isUpdateMyDetailsLoading = false;
              _isDisable = false;
            });
            snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
          }
        });
      }
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void resetPasswordAPICall() async {
    if (await Network.isConnected()) {
      if (mounted) FocusScope.of(context).unfocus();
      if (mounted) {
        MyAccountAPI.resetPasswordAPICall(
                context, PreferenceUtils.getLoginUserId(), oldPasswordController.text, newPasswordController.text, confirmPasswordController.text)
            .then((value) {
          if (value['StatusCode'] == 200) {
            setState(() {
              isResetPasswordLoading = false;
              _isDisable = false;
            });

            Navigator.pop(context);
            snackBarSuccessMsg(context, value['Message']);
          } else {
            setState(() {
              isResetPasswordLoading = false;
              _isDisable = false;
            });

            snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
          }
        });
      }
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void handleTabSelection() {
    if (_tabController.indexIsChanging) {
      switch (_tabController.index) {
        case 0:
          if (mounted) FocusScope.of(context).unfocus();
          buildFirstTabContent();
          break;
        case 1:
          if (mounted) FocusScope.of(context).unfocus();
          buildSecondTabContentChange();
          break;
        case 2:
          if (mounted) FocusScope.of(context).unfocus();
          currentPage = 1;
          partsList.clear();
          fetchData();
          //loadMoreData();
          buildBillingTabContent(partsList);
          break;

        /*case 3:
          _buildFourthTabContent();
          break;
        case 4:
          //_buildFifthTabContent();
          _buildFifthCardTabContent();
          break;*/
      }
    }
  }

  Future<void> fetchData() async {
    if (await Network.isConnected()) {
      try {
        setState(() {
          isLoading = true;
        });
        if (mounted) {
          final response = await MyAccountAPI.getBillingHistoryAPICall(context, currentPage.toString(), PreferenceUtils.getLoginUserId());

          if (response['StatusCode'] == 200) {
            setState(() {
              totalPages = response['totalPages'];
              /*if (currentPage == 1) {
            partsList = response['data'];
          } else {
            partsList.addAll(response['data']);
          }*/

              partsList.addAll(response['data']);
            });
            // Dismiss the progress indicator after data is set
            setState(() {
              isLoading = false;
            });
          } else {
            if (mounted) {
              snackBarErrorMsg(context, response != null ? response['Message'] : 'Invalid response from server');
            }
            setState(() {
              isLoading = false; // Dismiss the progress indicator in case of error
            });
          }
        }
      } on DioError catch (e) {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
        if (e.type == DioErrorType.connectionTimeout) {
        } else {}
      } catch (e) {
        setState(() {
          isLoading = false; // Dismiss the progress indicator in case of error
        });
        if (mounted) {
          snackBarErrorMsg(context, 'Error fetching data: $e');
        }
      }
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  Future<void> loadMoreData() async {
    try {
      if (!mounted) return; // Check if the widget is still mounted

      if (!isLoading) {
        setState(() {
          isLoading = true;
        });

        currentPage++;
        await fetchData();

        setState(() {
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void getDownloadInvoiceAPICall(String stripeId) async {
    EasyLoading.show();
    if (await Network.isConnected()) {
      if (mounted) {
        await MyAccountAPI.getDownloadInvoiceAPICall(context, stripeId).then((value) {
          if (value['StatusCode'] == 200) {
            EasyLoading.dismiss();
            setState(() {
              String invoiceUrl = value['data']['InvoicePDFURL'];
              if (invoiceUrl.isNotEmpty) {
                Navigation.push(
                    context,
                    PDFViewPage(
                      toolbarTitle: invoiceLbl.isNotEmpty ? invoiceLbl : 'Invoice',
                      url: invoiceUrl,
                    ));
              } else {
                snackBarErrorMsg(context, 'Invoice is not available');
              }
            });
          } else {
            EasyLoading.dismiss();
            snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
          }
        });
      }
    } else {
      EasyLoading.dismiss();
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  // Inside the _MyAccountPageState class:

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputAction? textInputAction,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    bool isPassword = false,
    VoidCallback? toggleVisibility,
    bool isObscured = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? Colors.white : Colors.grey.shade50,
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
        obscureText: isObscured,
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
            margin: const EdgeInsets.only(right: 12, left: 2),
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
          // Password visibility toggle
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isObscured ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    color: Colors.grey.shade600,
                  ),
                  onPressed: toggleVisibility,
                )
              : null,
          // Borders
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: ColorConfing.lightPrimaryColor, width: 2), // Use your correct color
          ),
          // >>> END: Placeholder Color, CHANGE ABOVE LINES: <<<
          filled: true,
          fillColor: enabled ? Colors.white : Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

class ConfigFormData {
  String chars = 'abdefghnryABDEFGHNQRY3468';
  int length = 6;
  double fontSize = 0;
  bool caseSensitive = false;
  Duration codeExpireAfter = const Duration(minutes: 10);

  @override
  String toString() {
    return '$chars$length$caseSensitive${codeExpireAfter.inMinutes}';
  }
}

class TabValues {
  static List<Tab> getTabs(BuildContext context, String person, String password, String billingHistory) {
    return [
      Tab(
        text: person.isNotEmpty ? person : AppLocalizations.of(context)!.myAcPersonTabLb,
      ),
      Tab(
        text: password.isNotEmpty ? password : AppLocalizations.of(context)!.myAcPasswordTabLb,
      ),
      Tab(
        text: billingHistory.isNotEmpty ? billingHistory : AppLocalizations.of(context)!.myAcBillingHistoryTabLb,
      ),
      /*Tab(
        icon: const Icon(Icons.subscriptions),
        text: AppLocalizations.of(context)!.myAcSubscriptionPlanTabLb,
      ),
      Tab(
        icon: const Icon(Icons.subscript),
        text: AppLocalizations.of(context)!.myAcEbayPlanTabLb,
      ),
      */
    ];
  }
}
