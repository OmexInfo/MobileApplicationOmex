// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String helloUser(Object username) {
    return 'Hello, $username!';
  }

  @override
  String get loginUserNameLb => 'Useremail';

  @override
  String get loginPasswordLb => 'Password';

  @override
  String get loginBtnLb => 'Login';

  @override
  String get dashToolBarTitle => 'Dashboard';

  @override
  String get dashMyPlanLb => 'My Plan';

  @override
  String get dashFitInfoLb => 'Fitment Information';

  @override
  String get dashFitInfoTlPartsLb => 'Total # of Parts';

  @override
  String get dashFitInfoTlFitmentLb => 'Total # of Fitment';

  @override
  String get dashFitInfoTlPartTypeLb => 'Total # of Part Type';

  @override
  String get dashFitInfoTlCollectionLb => 'Total Collection';

  @override
  String get dashFitInfoTlCollectionWithoutPartLb =>
      'Total Collection Without Parts';

  @override
  String get dashFitInfoTlUniversalPartLb => 'Total Universal Parts';

  @override
  String get dashUpdateFitInfoLb => 'Updated Info Since Last Data Submission';

  @override
  String get dashUpdateFitInfoTlPartsLb => 'Total # of Parts';

  @override
  String get dashUpdateFitInfoTlFitmentLb => 'Total # of Fitment';

  @override
  String get dashUpdateFitInfoTlPartTypeLb => 'Total # of Part Type';

  @override
  String get dashMostRecentExportLb => 'Most Recent Export';

  @override
  String get dashMostRecentExportDtLb => 'Export Date';

  @override
  String get dashMostRecentExportTypeLb => 'Export Type';

  @override
  String get dialogTitleMlAcLb => 'Add Multiple Account';

  @override
  String get dialogMsgMlMsgLb =>
      'Are you sure you want to add multiple account this app ?';

  @override
  String get dialogBtnMlYesLb => 'Cancel';

  @override
  String get dialogBtnMlNoLb => 'Add';

  @override
  String get myAcToolbarTitle => 'My Account';

  @override
  String get myAcPersonTabLb => 'Person';

  @override
  String get myAcPasswordTabLb => 'Password';

  @override
  String get myAcSubscriptionPlanTabLb => 'Subscription Plan';

  @override
  String get myAcEbayPlanTabLb => 'Ebay Plan';

  @override
  String get myAcBillingHistoryTabLb => 'Billing History';

  @override
  String get myAcPersonTabFirstName => 'First Name';

  @override
  String get myAcPersonTabLastName => 'Last Name';

  @override
  String get myAcPersonTabEmail => 'Email';

  @override
  String get myAcPersonTabPhoneNo => 'Phone No';

  @override
  String get myAcPersonTabWeChatId => 'WeChat ID';

  @override
  String get myAcPersonTabBtnUpdateInfo => 'Update Info';

  @override
  String get myAcPasswordEmail => 'Email';

  @override
  String get myAcPasswordCaptcha => 'Captcha';

  @override
  String get myAcPasswordBtnVC => 'Validate Code';

  @override
  String get myAcPasswordOld => 'Old Password';

  @override
  String get myAcPasswordNew => 'New Password';

  @override
  String get myAcPasswordConfirm => 'Confirm Password';

  @override
  String get myAcPasswordBtnRP => 'Reset Password';

  @override
  String get myAcSPYourPlan => 'Your Plan';

  @override
  String get myAcSPCS => 'Cancelled Subscription';

  @override
  String get myAcSPEditPlan => 'Edit Plan';

  @override
  String get myAcSPPlanCancelled => 'Plan Cancelled';

  @override
  String get myAcEPYourPlan => 'Your Plan';

  @override
  String get myAcEPCS => 'Cancelled Subscription';

  @override
  String get myAcEPEditPlan => 'Edit Plan';

  @override
  String get myAcEPPlanCancelled => 'Plan Cancelled';

  @override
  String get myAcBHBillingDt => 'Billing Date';

  @override
  String get myAcBHBillingYourPlan => 'Your Plan';

  @override
  String get drawerHomeLb => 'Home';

  @override
  String get drawerMyAccountLb => 'My Account';

  @override
  String get drawerMyPartsAndFitmentLb => 'My Parts & Fitment';

  @override
  String get drawerThemeLb => 'Theme';

  @override
  String get drawerLogoutLb => 'Logout';

  @override
  String get dialogTitleLogoutLb => 'Logout';

  @override
  String get dialogMsgLogoutLb => 'Are you sure you want to logout this app ?';

  @override
  String get dialogBtnYesLogoutLb => 'Yes';

  @override
  String get dialogBtnNoLogoutLb => 'No';

  @override
  String get loginScreenHeading => 'Login';

  @override
  String get loginUsernameLabel => 'User name';

  @override
  String get loginPasswordFieldHint => 'Enter your password';

  @override
  String get loginForgetPassword => 'Forget Password?';

  @override
  String get loginPrivacyPolicy => 'I agree to the privacy policy';

  @override
  String get loginValidatorUsernameEmpty => 'Please enter your username';

  @override
  String get loginValidatorUsernameLength => 'Username must be at least 3 characters';

  @override
  String get loginValidatorPasswordEmpty => 'Please enter your password';

  @override
  String get loginValidatorPasswordLength => 'Password must be at least 6 characters';

  @override
  String get loginSnackAcceptPrivacy => 'Please accept the Privacy Policy to proceed.';

  @override
  String get loginSnackSuccess => 'Login successful!';

  @override
  String get settingsSelectLanguageTitle => 'Select Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => 'Chinese';

  @override
  String get navEngineSpec => 'Engine Spec';

  @override
  String get navBulletin => 'Bulletin';

  @override
  String get navShopCounter => 'Shop Counter';

  @override
  String get navShopTools => 'Shop Tools';

  @override
  String get navEngineArticle => 'Engine Article';

  @override
  String get dashRetry => 'Retry';

  @override
  String get dashEngineSearchCardTitle => 'Engine Specification Search';

  @override
  String get dashEngineSearchCardSubtitle => 'Find detailed specifications for any engine';

  @override
  String get dashExitAppTitle => 'Exit App?';

  @override
  String get dashExitAppMessage => 'Are you sure you want to exit the application?';

  @override
  String get dashExitCancel => 'Cancel';

  @override
  String get dashExitConfirm => 'Exit';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionSearch => 'Search';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get loginResetPasswordTitle => 'Reset Password';

  @override
  String get loginResetPasswordSubtitle => 'Enter your details to reset your password';

  @override
  String get loginResetSendLink => 'Send Reset Link';

  @override
  String get loginResetLinkSent => 'Password reset link sent to your email!';

  @override
  String get loginValidatorEmailEmpty => 'Please enter your email';

  @override
  String get loginValidatorEmailInvalid => 'Please enter a valid email';

  @override
  String get loginSnackFailed => 'Login failed.';
}
