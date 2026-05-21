// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String helloUser(Object username) {
    return '你好，$username！';
  }

  @override
  String get loginUserNameLb => '用户电子邮件';

  @override
  String get loginPasswordLb => '密码';

  @override
  String get loginBtnLb => '登录';

  @override
  String get dashToolBarTitle => '仪表盘';

  @override
  String get dashMyPlanLb => '我的计划';

  @override
  String get dashFitInfoLb => '适配信息';

  @override
  String get dashFitInfoTlPartsLb => '总零件数';

  @override
  String get dashFitInfoTlFitmentLb => '总适配数';

  @override
  String get dashFitInfoTlPartTypeLb => '总零件类型数';

  @override
  String get dashFitInfoTlCollectionLb => '总收藏数';

  @override
  String get dashFitInfoTlCollectionWithoutPartLb => '不含零件的总收藏数';

  @override
  String get dashFitInfoTlUniversalPartLb => '总通用零件数';

  @override
  String get dashUpdateFitInfoLb => '自上次数据提交以来更新的信息';

  @override
  String get dashUpdateFitInfoTlPartsLb => '总零件数';

  @override
  String get dashUpdateFitInfoTlFitmentLb => '总适配数';

  @override
  String get dashUpdateFitInfoTlPartTypeLb => '总零件类型数';

  @override
  String get dashMostRecentExportLb => '最近导出';

  @override
  String get dashMostRecentExportDtLb => '导出日期';

  @override
  String get dashMostRecentExportTypeLb => '导出类型';

  @override
  String get dialogTitleMlAcLb => '添加多个帐户';

  @override
  String get dialogMsgMlMsgLb => '您确定要在此应用程序中添加多个帐户吗？';

  @override
  String get dialogBtnMlYesLb => '取消';

  @override
  String get dialogBtnMlNoLb => '添加';

  @override
  String get myAcToolbarTitle => '我的账户';

  @override
  String get myAcPersonTabLb => '个人信息';

  @override
  String get myAcPasswordTabLb => '密码';

  @override
  String get myAcSubscriptionPlanTabLb => '订阅计划';

  @override
  String get myAcEbayPlanTabLb => '易趣计划';

  @override
  String get myAcBillingHistoryTabLb => '账单记录';

  @override
  String get myAcPersonTabFirstName => '名';

  @override
  String get myAcPersonTabLastName => '姓';

  @override
  String get myAcPersonTabEmail => '邮箱';

  @override
  String get myAcPersonTabPhoneNo => '电话号码';

  @override
  String get myAcPersonTabWeChatId => '微信号';

  @override
  String get myAcPersonTabBtnUpdateInfo => '更新信息';

  @override
  String get myAcPasswordEmail => '邮箱';

  @override
  String get myAcPasswordCaptcha => '验证码';

  @override
  String get myAcPasswordBtnVC => '验证代码';

  @override
  String get myAcPasswordOld => '旧密码';

  @override
  String get myAcPasswordNew => '新密码';

  @override
  String get myAcPasswordConfirm => '确认密码';

  @override
  String get myAcPasswordBtnRP => '重置密码';

  @override
  String get myAcSPYourPlan => '您的计划';

  @override
  String get myAcSPCS => '已取消订阅';

  @override
  String get myAcSPEditPlan => '编辑计划';

  @override
  String get myAcSPPlanCancelled => '计划已取消';

  @override
  String get myAcEPYourPlan => '您的计划';

  @override
  String get myAcEPCS => '已取消订阅';

  @override
  String get myAcEPEditPlan => '编辑计划';

  @override
  String get myAcEPPlanCancelled => '计划已取消';

  @override
  String get myAcBHBillingDt => '账单日期';

  @override
  String get myAcBHBillingYourPlan => '您的计划';

  @override
  String get drawerHomeLb => '首页';

  @override
  String get drawerMyAccountLb => '我的帐户';

  @override
  String get drawerMyPartsAndFitmentLb => '我的零件和配件';

  @override
  String get drawerThemeLb => '主题';

  @override
  String get drawerLogoutLb => '登出';

  @override
  String get dialogTitleLogoutLb => '退出登录';

  @override
  String get dialogMsgLogoutLb => '您确定要退出此应用程序吗？';

  @override
  String get dialogBtnYesLogoutLb => '是';

  @override
  String get dialogBtnNoLogoutLb => '否';

  @override
  String get loginScreenHeading => '登录';

  @override
  String get loginUsernameLabel => '用户名';

  @override
  String get loginPasswordFieldHint => '请输入密码';

  @override
  String get loginForgetPassword => '忘记密码？';

  @override
  String get loginPrivacyPolicy => '我同意隐私政策';

  @override
  String get loginValidatorUsernameEmpty => '请输入用户名';

  @override
  String get loginValidatorUsernameLength => '用户名至少 3 个字符';

  @override
  String get loginValidatorPasswordEmpty => '请输入密码';

  @override
  String get loginValidatorPasswordLength => '密码至少 6 个字符';

  @override
  String get loginSnackAcceptPrivacy => '请先同意隐私政策。';

  @override
  String get loginSnackSuccess => '登录成功！';

  @override
  String get settingsSelectLanguageTitle => '选择语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageEnglish => '英语';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get navEngineSpec => '发动机规格';

  @override
  String get navBulletin => '公告';

  @override
  String get navShopCounter => '门店柜台';

  @override
  String get navShopTools => '车间工具';

  @override
  String get navEngineArticle => '发动机文章';

  @override
  String get dashRetry => '重试';

  @override
  String get dashEngineSearchCardTitle => '发动机规格搜索';

  @override
  String get dashEngineSearchCardSubtitle => '查找任意发动机的详细规格';

  @override
  String get dashExitAppTitle => '退出应用？';

  @override
  String get dashExitAppMessage => '确定要退出应用吗？';

  @override
  String get dashExitCancel => '取消';

  @override
  String get dashExitConfirm => '退出';

  @override
  String get actionClear => '清除';

  @override
  String get actionSearch => '搜索';

  @override
  String get dialogCancel => '取消';

  @override
  String get loginResetPasswordTitle => '重置密码';

  @override
  String get loginResetPasswordSubtitle => '输入信息以重置密码';

  @override
  String get loginResetSendLink => '发送重置链接';

  @override
  String get loginResetLinkSent => '重置链接已发送至您的邮箱！';

  @override
  String get loginValidatorEmailEmpty => '请输入邮箱';

  @override
  String get loginValidatorEmailInvalid => '请输入有效的邮箱';

  @override
  String get loginSnackFailed => '登录失败。';
}
