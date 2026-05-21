import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pcfitment/api/dashboard_api.dart';
import 'package:pcfitment/api/login_api.dart';
import 'package:pcfitment/component/button.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/database/database_helper.dart';
import 'package:pcfitment/model/lang_model.dart';
import 'package:pcfitment/screen/Dashboard.dart';
import 'package:pcfitment/apihandle/app_exceptions.dart';
import 'package:pcfitment/services/notification_services.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';
import 'package:unique_identifier/unique_identifier.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../l10n/app_localizations.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  TextEditingController userEmailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isObscured = true;
  bool? isAPITermCondition;
  bool? isAPIPrivacyPolicy;
  bool isTermCondition = false;
  bool isPrivacyPolicy = false;
  var tcUrl = '';
  var ppUrl = '';
  bool isShow = true;

  double loadingProgress = 0.0;
  bool? isShowTCPP;
  bool isLoading = false;

  String loginUserEmailLbl = '';
  String loginUserPasswordLbl = '';
  String loginUserBtnLbl = '';
  String loginTermsLbl = '';
  String loginPPLbl = '';
  String loginCancelLbl = '';
  String loginAcceptLbl = '';

  NotificationServices notificationServices = NotificationServices();

  late AnimationController animationController;

  String _identifier = 'Unknown';
  String? _modelName;
  String? _modelNumber;
  String? _osVersion;
  String? _deviceAndroidIos;
  bool _isDisable = false;

  @override
  void initState() {
    super.initState();
    initDeviceInfo();
    initUniqueIdentifierState();

    notificationServices.getToken().then((value) => {
          if (value.isNotEmpty)
            {
              PreferenceUtils.setFCMId(value),
            }
        });

    animationController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    languagesDetailsAPICall();
  }

  @override
  void dispose() {
    userEmailController.dispose();
    passwordController.dispose();
    animationController.dispose();
    super.dispose();
  }

  Future<void> initUniqueIdentifierState() async {
    String? identifier;
    try {
      identifier = await UniqueIdentifier.serial;
    } on PlatformException {
      identifier = 'Failed to get Unique Identifier';
    }

    if (!mounted) return;

    setState(() {
      _identifier = identifier!;
      PreferenceUtils.setDeviceId(_identifier);
    });
  }

  Future<void> initDeviceInfo() async {
    final deviceInfoPlugin = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        setState(() {
          _modelName = androidInfo.model;
          _modelNumber = androidInfo.device;
          _osVersion = androidInfo.version.release;
          _deviceAndroidIos = "ANDROID";

          PreferenceUtils.setModelName(_modelName!);
          PreferenceUtils.setWhichDevice(_deviceAndroidIos!);
          PreferenceUtils.setModelNumber(_modelNumber!);
          PreferenceUtils.setOSVersion(_osVersion!);
        });
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        setState(() {
          _modelName = iosInfo.name;
          _modelNumber = iosInfo.model;
          _osVersion = iosInfo.systemVersion;
          _deviceAndroidIos = "IOS";

          PreferenceUtils.setModelName(_modelName!);
          PreferenceUtils.setWhichDevice(_deviceAndroidIos!);
          PreferenceUtils.setModelNumber(_modelNumber!);
          PreferenceUtils.setOSVersion(_osVersion!);
        });
      }
    } catch (e) {
      setState(() {
        _modelName = 'Unknown';
        _modelNumber = 'Unknown';
        _osVersion = 'Unknown';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.white, statusBarIconBrightness: Brightness.light));

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20.0), child: _buildLoginCard())),
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), spreadRadius: 0, blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [_buildLogo(), const SizedBox(height: 20), _buildLoginForm()],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        SizedBox(height: 100, child: Image.asset('assets/images/ic_app_logo.png', fit: BoxFit.contain)),
        Text('Welcome Back', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.grey[800])),
        const SizedBox(height: 4),
        Text('Sign in to your account', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        _buildEmailField(),
        const SizedBox(height: 20),
        _buildPasswordField(),
        const SizedBox(height: 24),
        if (isAPITermCondition != null && !isAPITermCondition!) _buildTermsAndPrivacy(),
        const SizedBox(height: 32),
        _buildLoginButton(),
      ],
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: userEmailController,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
          labelText: loginUserEmailLbl.isNotEmpty ? loginUserEmailLbl : AppLocalizations.of(context)!.loginUserNameLb,
          prefixIcon: Icon(Icons.email_outlined, color: Colors.grey[600]),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordController,
      textInputAction: TextInputAction.done,
      obscureText: isObscured,
      decoration: InputDecoration(
        labelText: loginUserPasswordLbl.isNotEmpty ? loginUserPasswordLbl : AppLocalizations.of(context)!.loginPasswordLb,
        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: IconButton(
            onPressed: toggleObscured, icon: Icon(isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey[600])),
      ),
    );
  }

  Widget _buildTermsAndPrivacy() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Checkbox(
                  value: isTermCondition,
                  onChanged: (value) => termsConditionBottomDialog(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => termsConditionBottomDialog(context),
                    child: Text(
                      loginTermsLbl.isNotEmpty ? loginTermsLbl : "Terms & Condition",
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => privacyPolicyBottomDialog(context),
            child: Text(
              loginPPLbl.isNotEmpty ? loginPPLbl : "Privacy Policy",
              style: const TextStyle(
                color: Colors.red,
                fontSize: 14,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: CustomButton(
        buttonText: loginUserBtnLbl.isNotEmpty ? loginUserBtnLbl : AppLocalizations.of(context)!.loginBtnLb,
        onPressed: errorLens,
        isLoading: isLoading,
        isDisable: _isDisable,
      ),
    );
  }

  void toggleObscured() {
    setState(() {
      isObscured = !isObscured;
    });
  }

  bool isEmailValid(String email) {
    final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
    return emailRegex.hasMatch(email);
  }

  Future<void> getDeviceDetails() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      if (kDebugMode) {
        print(androidInfo.id);
      }
      PreferenceUtils.setDeviceId(androidInfo.id);
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      if (kDebugMode) {
        print(iosInfo.identifierForVendor);
      }
      PreferenceUtils.setDeviceId(iosInfo.identifierForVendor!);
    }
  }

  Future<void> languagesDetailsAPICall() async {
    if (await Network.isConnected()) {
      try {
        if (mounted) {
          final response = await DashboardAPI.getLanguageDetailsAPICall(context, PreferenceUtils.getSystemLangCode(), PreferenceUtils.getDeviceId());

          if (response['StatusCode'] == 200) {
            setState(() {
              isAPITermCondition =
                  bool.parse(response['data']['TermsAndConditionAndPrivacyPolicies']['IsTermsAndConditionAccept'].toString().toLowerCase());
              isAPIPrivacyPolicy = bool.parse(response['data']['TermsAndConditionAndPrivacyPolicies']['IsPrivacyPolicyAccept'].toString().toLowerCase());
              tcUrl = response['data']['TermsAndConditionAndPrivacyPolicies']['TermsAndConditionLink'];
              ppUrl = response['data']['TermsAndConditionAndPrivacyPolicies']['PrivacyPolicyLink'];

              isTermCondition = isAPITermCondition!;
              isPrivacyPolicy = isAPIPrivacyPolicy!;

              PreferenceUtils.setTermsCondition(isTermCondition.toString());
              PreferenceUtils.setPrivacyPolicy(isPrivacyPolicy.toString());
            });

            DatabaseHelperNew dbHelper = DatabaseHelperNew.instance;
            await dbHelper.deleteTable(DatabaseHelperNew.langTable);

            List<dynamic> languagesDetailsList = response['data']['LanguageWiseLabels'];
            List<LangModel> languagesData = languagesDetailsList.map((data) => LangModel.fromJson(data)).toList();
            await dbHelper.insertLang(languagesData);
            loginUserEmailLbl = await LanguageChange().strTranslatedValue('Useremail');
            loginUserPasswordLbl = await LanguageChange().strTranslatedValue('Password');
            loginUserBtnLbl = await LanguageChange().strTranslatedValue('Login');
            loginCancelLbl = await LanguageChange().strTranslatedValue('Cancel');
            setState(() {});
          } else {
            if (mounted) snackBarErrorMsg(context, response != null ? response['Message'] : 'Invalid response from server');
          }
        }
      } catch (e) {
        if (mounted) snackBarErrorMsg(context, Constants.somethingWrongMsg);
      }
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void errorLens() {
    try {
      if (userEmailController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter user email.");
      } else if (!isEmailValid(userEmailController.text)) {
        snackBarErrorMsg(context, "Please enter valid user email.");
      } else if (passwordController.text.isEmpty) {
        snackBarErrorMsg(context, "Please enter password.");
      } else if (!isTermCondition) {
        snackBarErrorMsg(context, "Please accept terms & condition");
      } else {
        setState(() {
          isLoading = true;
          _isDisable = true;
        });
        useDioLoginAPICall();
      }
    } catch (e) {
      snackBarErrorMsg(context, e.toString());
    }
  }

  void useDioLoginAPICall() async {
    if (await Network.isConnected()) {
      try {
        if (mounted) {
          LoginAPI.loginAPICall(
                  context,
                  userEmailController.text,
                  passwordController.text,
                  PreferenceUtils.getFCMId(),
                  PreferenceUtils.getDeviceId(),
                  PreferenceUtils.getTermsCondition(),
                  PreferenceUtils.getPrivacyPolicy(),
                  PreferenceUtils.getWhichDevice(),
                  PreferenceUtils.getModelName())
              .then((value) async {
            if (value['StatusCode'] == 200) {
              setState(() {
                isLoading = false;
                _isDisable = false;
              });

              PreferenceUtils.setAuthToken('Bearer ${value['data']['token']}');
              dynamic userIdValue = value['data']['Id'];
              String userIdAsString = userIdValue != null ? userIdValue.toString() : '';
              PreferenceUtils.setLoginUserId(userIdAsString);
              PreferenceUtils.setLoginEmail(value['data']['Email']);
              PreferenceUtils.setLoginUserName(value['data']['TenantName']);
              PreferenceUtils.setLoginPassword(passwordController.text);

              if (mounted) FocusScope.of(context).unfocus();
              insertDBLoginData(context, value['data']['TenantName'], userEmailController.text, passwordController.text, userIdAsString, value['Message']);
            } else {
              setState(() {
                isLoading = false;
                _isDisable = false;
              });

              passwordController.text = "";
              passwordController.clear();

              snackBarErrorMsg(context, value != null ? value['Message'] : 'Invalid response from server');
            }
          }).catchError((error) {
            handleError(error);
          });
        }
      } catch (e) {
        setState(() {
          isLoading = false;
          _isDisable = false;
        });

        handleError(e);
      }
    } else {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
    }
  }

  void useHttpLoginAPICall() {
    LoginAPI().validUserAPI(email: userEmailController.text, password: passwordController.text).then((value) => {
          if (value['StatusCode'] == 200)
            {
              PreferenceUtils.setAuthToken('Bearer ${value['data']['token']}'),
              PreferenceUtils.setLoginUserId(value['data']['Id']),
              PreferenceUtils.setLoginEmail(value['data']['Email']),
              PreferenceUtils.setLoginUserName(value['data']['TenantName']),
              PreferenceUtils.setLoginPassword(passwordController.text),
              Navigation.pushRemoveUntil(context, const DashboardPage()),
              snackBarSuccessMsg(context, value['message']),
            }
          else
            {
              snackBarErrorMsg(context, value['message']),
            },
        });
  }

  void handleError(error) {
    setState(() {
      isLoading = false;
      _isDisable = false;
    });

    if (error is BadRequestException) {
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

  void insertDBLoginData(BuildContext context, String username, String userEmail, String password, String userId, String msg) async {
    DatabaseHelperNew dbHelper = DatabaseHelperNew.instance;
    Map<String, dynamic> user = {
      DatabaseHelperNew.columnLoginUserName: username,
      DatabaseHelperNew.columnLoginUserEmail: userEmail,
      DatabaseHelperNew.columnLoginUserPassword: password,
      DatabaseHelperNew.columnLoginUserId: userId,
    };

    await dbHelper.insertUser(user).then((value) => {
          Navigation.pushRemoveUntil(context, const DashboardPage()),
          snackBarSuccessMsg(context, msg),
        });
  }

  void showWebView(BuildContext context) {
    final controller = WebViewController.fromPlatformCreationParams(const PlatformWebViewControllerCreationParams())
      ..loadRequest(Uri.parse('https://pcfitmenttest.partsconnect.co/terms-condition'));

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) => Scaffold(
        body: WebViewWidget(controller: controller, gestureRecognizers: {Factory(() => EagerGestureRecognizer())}),
      ),
    );
  }

  void termsConditionBottomDialog(BuildContext context) {
    final webViewController = WebViewController.fromPlatformCreationParams(const PlatformWebViewControllerCreationParams())
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(tcUrl));

    showModalBottomSheet(
      isScrollControlled: true,
      isDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return _buildBottomSheet(
          context,
          loginTermsLbl.isNotEmpty ? loginTermsLbl : 'Terms & Condition',
          webViewController,
          () {
            setState(() {
              isTermCondition = !isTermCondition;
              Navigator.pop(context);
              PreferenceUtils.setTermsCondition(isTermCondition.toString());
              if (mounted) {
                FocusScope.of(context).unfocus();
              }
            });
          },
          isTermCondition,
        );
      },
    );
  }

  void privacyPolicyBottomDialog(BuildContext context) {
    final controller = WebViewController.fromPlatformCreationParams(const PlatformWebViewControllerCreationParams())
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(ppUrl));

    showModalBottomSheet(
      isScrollControlled: true,
      isDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return _buildBottomSheet(
          context,
          loginPPLbl.isNotEmpty ? loginPPLbl : 'Privacy Policy',
          controller,
          () {
            setState(() {
              isPrivacyPolicy = !isPrivacyPolicy;
              Navigator.pop(context);
              PreferenceUtils.setPrivacyPolicy(isPrivacyPolicy.toString());
              if (mounted) {
                FocusScope.of(context).unfocus();
              }
            });
          },
          isPrivacyPolicy,
        );
      },
    );
  }

  Widget _buildBottomSheet(BuildContext context, String title, WebViewController controller, VoidCallback onAccept, bool isAccepted) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: WebViewWidget(
              controller: controller,
              gestureRecognizers: {Factory(() => EagerGestureRecognizer())},
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: onAccept,
                icon: Icon(isAccepted ? Icons.check_circle : Icons.check_circle_outline),
                label: Text(loginAcceptLbl.isNotEmpty ? loginAcceptLbl : 'Accept'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAccepted ? Colors.green : Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
