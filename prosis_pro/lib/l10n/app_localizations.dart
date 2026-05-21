import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fallback.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('nl'),
    Locale('da'),
    Locale('de'),
    Locale('it'),
    Locale('sv'),
  ];

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {username}!'**
  String helloUser(Object username);

  /// No description provided for @loginUserNameLb.
  ///
  /// In en, this message translates to:
  /// **'Useremail'**
  String get loginUserNameLb;

  /// No description provided for @loginPasswordLb.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLb;

  /// No description provided for @loginBtnLb.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginBtnLb;

  /// No description provided for @dashToolBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashToolBarTitle;

  /// No description provided for @dashMyPlanLb.
  ///
  /// In en, this message translates to:
  /// **'My Plan'**
  String get dashMyPlanLb;

  /// No description provided for @dashFitInfoLb.
  ///
  /// In en, this message translates to:
  /// **'Fitment Information'**
  String get dashFitInfoLb;

  /// No description provided for @dashFitInfoTlPartsLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Parts'**
  String get dashFitInfoTlPartsLb;

  /// No description provided for @dashFitInfoTlFitmentLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Fitment'**
  String get dashFitInfoTlFitmentLb;

  /// No description provided for @dashFitInfoTlPartTypeLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Part Type'**
  String get dashFitInfoTlPartTypeLb;

  /// No description provided for @dashFitInfoTlCollectionLb.
  ///
  /// In en, this message translates to:
  /// **'Total Collection'**
  String get dashFitInfoTlCollectionLb;

  /// No description provided for @dashFitInfoTlCollectionWithoutPartLb.
  ///
  /// In en, this message translates to:
  /// **'Total Collection Without Parts'**
  String get dashFitInfoTlCollectionWithoutPartLb;

  /// No description provided for @dashFitInfoTlUniversalPartLb.
  ///
  /// In en, this message translates to:
  /// **'Total Universal Parts'**
  String get dashFitInfoTlUniversalPartLb;

  /// No description provided for @dashUpdateFitInfoLb.
  ///
  /// In en, this message translates to:
  /// **'Updated Info Since Last Data Submission'**
  String get dashUpdateFitInfoLb;

  /// No description provided for @dashUpdateFitInfoTlPartsLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Parts'**
  String get dashUpdateFitInfoTlPartsLb;

  /// No description provided for @dashUpdateFitInfoTlFitmentLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Fitment'**
  String get dashUpdateFitInfoTlFitmentLb;

  /// No description provided for @dashUpdateFitInfoTlPartTypeLb.
  ///
  /// In en, this message translates to:
  /// **'Total # of Part Type'**
  String get dashUpdateFitInfoTlPartTypeLb;

  /// No description provided for @dashMostRecentExportLb.
  ///
  /// In en, this message translates to:
  /// **'Most Recent Export'**
  String get dashMostRecentExportLb;

  /// No description provided for @dashMostRecentExportDtLb.
  ///
  /// In en, this message translates to:
  /// **'Export Date'**
  String get dashMostRecentExportDtLb;

  /// No description provided for @dashMostRecentExportTypeLb.
  ///
  /// In en, this message translates to:
  /// **'Export Type'**
  String get dashMostRecentExportTypeLb;

  /// No description provided for @dialogTitleMlAcLb.
  ///
  /// In en, this message translates to:
  /// **'Add Multiple Account'**
  String get dialogTitleMlAcLb;

  /// No description provided for @dialogMsgMlMsgLb.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to add multiple account this app ?'**
  String get dialogMsgMlMsgLb;

  /// No description provided for @dialogBtnMlYesLb.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dialogBtnMlYesLb;

  /// No description provided for @dialogBtnMlNoLb.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get dialogBtnMlNoLb;

  /// No description provided for @myAcToolbarTitle.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAcToolbarTitle;

  /// No description provided for @myAcPersonTabLb.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get myAcPersonTabLb;

  /// No description provided for @myAcPasswordTabLb.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get myAcPasswordTabLb;

  /// No description provided for @myAcSubscriptionPlanTabLb.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plan'**
  String get myAcSubscriptionPlanTabLb;

  /// No description provided for @myAcEbayPlanTabLb.
  ///
  /// In en, this message translates to:
  /// **'Ebay Plan'**
  String get myAcEbayPlanTabLb;

  /// No description provided for @myAcBillingHistoryTabLb.
  ///
  /// In en, this message translates to:
  /// **'Billing History'**
  String get myAcBillingHistoryTabLb;

  /// No description provided for @myAcPersonTabFirstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get myAcPersonTabFirstName;

  /// No description provided for @myAcPersonTabLastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get myAcPersonTabLastName;

  /// No description provided for @myAcPersonTabEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get myAcPersonTabEmail;

  /// No description provided for @myAcPersonTabPhoneNo.
  ///
  /// In en, this message translates to:
  /// **'Phone No'**
  String get myAcPersonTabPhoneNo;

  /// No description provided for @myAcPersonTabWeChatId.
  ///
  /// In en, this message translates to:
  /// **'WeChat ID'**
  String get myAcPersonTabWeChatId;

  /// No description provided for @myAcPersonTabBtnUpdateInfo.
  ///
  /// In en, this message translates to:
  /// **'Update Info'**
  String get myAcPersonTabBtnUpdateInfo;

  /// No description provided for @myAcPasswordEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get myAcPasswordEmail;

  /// No description provided for @myAcPasswordCaptcha.
  ///
  /// In en, this message translates to:
  /// **'Captcha'**
  String get myAcPasswordCaptcha;

  /// No description provided for @myAcPasswordBtnVC.
  ///
  /// In en, this message translates to:
  /// **'Validate Code'**
  String get myAcPasswordBtnVC;

  /// No description provided for @myAcPasswordOld.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get myAcPasswordOld;

  /// No description provided for @myAcPasswordNew.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get myAcPasswordNew;

  /// No description provided for @myAcPasswordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get myAcPasswordConfirm;

  /// No description provided for @myAcPasswordBtnRP.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get myAcPasswordBtnRP;

  /// No description provided for @myAcSPYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your Plan'**
  String get myAcSPYourPlan;

  /// No description provided for @myAcSPCS.
  ///
  /// In en, this message translates to:
  /// **'Cancelled Subscription'**
  String get myAcSPCS;

  /// No description provided for @myAcSPEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Plan'**
  String get myAcSPEditPlan;

  /// No description provided for @myAcSPPlanCancelled.
  ///
  /// In en, this message translates to:
  /// **'Plan Cancelled'**
  String get myAcSPPlanCancelled;

  /// No description provided for @myAcEPYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your Plan'**
  String get myAcEPYourPlan;

  /// No description provided for @myAcEPCS.
  ///
  /// In en, this message translates to:
  /// **'Cancelled Subscription'**
  String get myAcEPCS;

  /// No description provided for @myAcEPEditPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit Plan'**
  String get myAcEPEditPlan;

  /// No description provided for @myAcEPPlanCancelled.
  ///
  /// In en, this message translates to:
  /// **'Plan Cancelled'**
  String get myAcEPPlanCancelled;

  /// No description provided for @myAcBHBillingDt.
  ///
  /// In en, this message translates to:
  /// **'Billing Date'**
  String get myAcBHBillingDt;

  /// No description provided for @myAcBHBillingYourPlan.
  ///
  /// In en, this message translates to:
  /// **'Your Plan'**
  String get myAcBHBillingYourPlan;

  /// No description provided for @drawerHomeLb.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get drawerHomeLb;

  /// No description provided for @drawerMyAccountLb.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get drawerMyAccountLb;

  /// No description provided for @drawerMyPartsAndFitmentLb.
  ///
  /// In en, this message translates to:
  /// **'My Parts & Fitment'**
  String get drawerMyPartsAndFitmentLb;

  /// No description provided for @drawerThemeLb.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get drawerThemeLb;

  /// No description provided for @drawerLogoutLb.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get drawerLogoutLb;

  /// No description provided for @dialogTitleLogoutLb.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get dialogTitleLogoutLb;

  /// No description provided for @dialogMsgLogoutLb.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout this app ?'**
  String get dialogMsgLogoutLb;

  /// No description provided for @dialogBtnYesLogoutLb.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get dialogBtnYesLogoutLb;

  /// No description provided for @dialogBtnNoLogoutLb.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get dialogBtnNoLogoutLb;

  String get loginScreenHeading;
  String get loginUsernameLabel;
  String get loginPasswordFieldHint;
  String get loginForgetPassword;
  String get loginPrivacyPolicy;
  String get loginValidatorUsernameEmpty;
  String get loginValidatorUsernameLength;
  String get loginValidatorPasswordEmpty;
  String get loginValidatorPasswordLength;
  String get loginSnackAcceptPrivacy;
  String get loginSnackSuccess;

  String get settingsSelectLanguageTitle;
  String get settingsLanguageSystem;
  String get settingsLanguageEnglish;
  String get settingsLanguageChinese;

  String get navEngineSpec;
  String get navBulletin;
  String get navShopCounter;
  String get navShopTools;
  String get navEngineArticle;

  String get dashRetry;
  String get dashEngineSearchCardTitle;
  String get dashEngineSearchCardSubtitle;
  String get dashExitAppTitle;
  String get dashExitAppMessage;
  String get dashExitCancel;
  String get dashExitConfirm;
  String get actionClear;
  String get actionSearch;
  String get dialogCancel;

  String get loginResetPasswordTitle;
  String get loginResetPasswordSubtitle;
  String get loginResetSendLink;
  String get loginResetLinkSent;
  String get loginValidatorEmailEmpty;
  String get loginValidatorEmailInvalid;
  String get loginSnackFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'fr',
    'nl',
    'da',
    'de',
    'it',
    'sv',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsFallback('es');
    case 'fr':
      return AppLocalizationsFallback('fr');
    case 'nl':
      return AppLocalizationsFallback('nl');
    case 'da':
      return AppLocalizationsFallback('da');
    case 'de':
      return AppLocalizationsFallback('de');
    case 'it':
      return AppLocalizationsFallback('it');
    case 'sv':
      return AppLocalizationsFallback('sv');
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
