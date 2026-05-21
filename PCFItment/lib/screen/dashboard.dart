import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pcfitment/component/button.dart';
import 'package:pcfitment/component/dashboard_icon.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/database/database_helper.dart';
import 'package:pcfitment/screen/auto_sync.dart';
import 'package:pcfitment/screen/help.dart';
import 'package:pcfitment/screen/amazon.dart';
import 'package:pcfitment/screen/my_account.dart';
import 'package:pcfitment/screen/my_fitment.dart';
import 'package:pcfitment/screen/notification.dart';
import 'package:pcfitment/screen/ebay.dart';
import 'package:pcfitment/screen/walmart.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/utils/utils.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../controller/dashboard_controller.dart';
import '../l10n/app_localizations.dart';
import 'login.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DateTime? currentBackPressTime;
  final DashboardController controller = Get.put(DashboardController());

  // @override
  // void initState() {
  //   super.initState();
  //   controller.isMounted = true;
  //   PreferenceUtils.setIsLogin('true');
  //   _initializeData();
  // }

  // Future<void> _initializeData() async {
  //   await controller.dataLableFetch();
  //   if (mounted) {
  //     setState(() {});
  //     controller.init(context);
  //     controller.loadMultipleUserList();
  //     controller.appInfo();
  //   }
  // }

  @override
  void initState() {
    super.initState();
    controller.isMounted = true;
    _initializeData(); // Fire and forget; don't block initState
  }

  Future<void> _initializeData() async {
    unawaited(PreferenceUtils.setIsLogin('true'));
    controller.appInfo();
    try {
      await controller.dataLableFetch();
      if (!mounted) return;
      await Future.wait<void>([
        controller.init(context),
        controller.loadMultipleUserList(),
      ]);
    } catch (e) {
      debugPrint('Initialization error: $e');
      if (mounted) {}
    }
  }

  @override
  void dispose() {
    controller.userNameController.dispose();
    controller.passwordController.dispose();
    controller.isMounted = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: PopScope(
          canPop: false,
          onPopInvoked: (didPop) async {
            if (!didPop) {
              final shouldPop = await _onWillPop();
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            }
          },
          child: _buildBody(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: GestureDetector(
        onTap: () => _showMultipleAccountBottomDialog(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                PreferenceUtils.getLoginEmail(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => _showMultipleAccountBottomDialog(context),
          icon: const Icon(Icons.people_alt_outlined),
          tooltip: 'Switch Account',
        ),
        controller.isPlanExpiredCheck == 'no'
            ? IconButton(
                onPressed: () =>
                    Navigation.push(context, const NotificationPage()),
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Notifications',
              )
            : const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildBody() {
    return Obx(() {
      if (controller.internetConnectionCheck.value == false) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: _buildShimmerContent(),
        );
      }

      if (!controller.internetConnectionCheck.value) {
        return CustomMsgShow(
          imagePath: 'assets/images/ic_no_internet.png',
          buttonText: controller.retryBtnLbl,
          msgText: controller.internetTitleLbl,
          additionalText: controller.internetMsgLbl,
          onPressed: () =>
              Navigation.pushReplacement(context, const DashboardPage()),
        );
      }

      if (controller.isDashContentLoading.value) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: _buildShimmerContent(),
        );
      }

      return controller.isPlanExpiredCheck == 'no'
          ? _buildMainContent()
          : _buildUpgradePlan();
    });
  }

  Widget _buildShimmerContent() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildShimmerDashboardGrid(),
            const SizedBox(height: 16),
            _buildShimmerCard(height: 150),
            const SizedBox(height: 16),
            _buildShimmerCard(height: 250),
            const SizedBox(height: 16),
            _buildShimmerCard(height: 200),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerDashboardGrid() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: getCrossAxisCount(context),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
          ),
          itemCount: 11,
          itemBuilder: (context, index) => _buildShimmerIcon(),
        ),
      ),
    );
  }

  Widget _buildShimmerIcon() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 8,
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Container(
            height: 60,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(width: 24, height: 24, color: Colors.white),
                const SizedBox(width: 12),
                Container(width: 150, height: 18, color: Colors.white),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: List.generate(3, (index) => _buildShimmerStatRow()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerStatRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(width: 120, height: 14, color: Colors.white),
          Container(
            width: 60,
            height: 24,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12)),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDashboardGrid(),
            const SizedBox(height: 16),
            _buildPlanCard(),
            const SizedBox(height: 16),
            _buildFitmentInfoCard(),
            const SizedBox(height: 16),
            controller.isMostRecentExpo
                ? _buildMostRecentExport()
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardGrid() {
    final dashboardItems = _getDashboardItems();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: getCrossAxisCount(context),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
          ),
          itemCount: dashboardItems.length,
          itemBuilder: (context, index) => dashboardItems[index],
        ),
      ),
    );
  }

  List<Widget> _getDashboardItems() {
    return [
      DashboardIcon(
        text: controller.homeLbl.value,
        onPressed: () {
          setState(() {});
        },
        imagePath: 'assets/icon/ic_home_01.png',
        iconColor: Colors.red,
      ),
      DashboardIcon(
        text: controller.myPartAndFitmentLbl.value,
        onPressed: () => Navigation.push(context, const MyPatsAndFitmentPage()),
        imagePath: 'assets/icon/ic_fitment_01.png',
        iconColor: Colors.cyan,
      ),
      DashboardIcon(
        text: controller.submitToAmzLbl,
        onPressed: () => Navigation.push(
          context,
          SubmitToAmazonPage(toolbarTitle: controller.submitToAmzLbl),
        ),
        imagePath: 'assets/icon/ic_amazon_01.png',
        iconColor: Colors.blue,
      ),
      DashboardIcon(
        text: controller.submitToWallmartLbl,
        onPressed: () => Navigation.push(
          context,
          SubmitToWalmartPage(toolbarTitle: controller.submitToWallmartLbl),
        ),
        imagePath: 'assets/icon/ic_walmart_01.png',
        iconColor: Colors.green,
      ),
      DashboardIcon(
        text: controller.submitToEbayLbl,
        onPressed: () => Navigation.push(
          context,
          SubmitToeBayPage(toolbarTitle: controller.submitToEbayLbl),
        ),
        imagePath: 'assets/icon/ic_ebay_01.png',
        iconColor: Colors.orange,
      ),
      DashboardIcon(
        text: controller.submitTicketLbl,
        onPressed: () => _launchURL(
            'https://partsconnect.zendesk.com/hc/en-us/requests/new'),
        imagePath: 'assets/icon/ic_submit_ticket_01.png',
        iconColor: Colors.pink,
      ),
      DashboardIcon(
        text: controller.myAccountLbl,
        onPressed: () => Navigation.push(context, const MyAccountPage()),
        imagePath: 'assets/icon/ic_user_01.png',
        iconColor: Colors.grey,
      ),
      DashboardIcon(
        text: controller.autoSyncLbl,
        onPressed: () => Navigation.push(
          context,
          AutoSyncPage(toolbarTitle: controller.autoSyncLbl),
        ),
        imagePath: 'assets/icon/ic_sync.png',
        iconColor: Colors.brown,
      ),
      DashboardIcon(
        text: controller.helpLbl,
        onPressed: () => Navigation.push(
          context,
          HelpPage(toolbarTitle: controller.helpLbl),
        ),
        imagePath: 'assets/icon/ic_help_01.png',
        iconColor: Colors.purple[400],
      ),
      DashboardIcon(
        text: controller.languageLbl,
        onPressed: () => _showLanguagesBottomDialog(context),
        imagePath: 'assets/icon/ic_language_01.png',
        iconColor: Colors.deepOrange,
      ),
      DashboardIcon(
        text: controller.logoutLbl,
        onPressed: () => _showLogoutBottomDialog(context),
        imagePath: 'assets/icon/ic_logout_01.png',
        iconColor: Colors.black,
      ),
    ];
  }

  Widget _buildPlanCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade300, Colors.blue.shade100],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.card_membership, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  controller.myPanLbl.isNotEmpty
                      ? controller.myPanLbl
                      : AppLocalizations.of(context)!.dashMyPlanLb,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(Icons.subscriptions, controller.strRunningPlan,
                    Colors.blue),
                const SizedBox(height: 8),
                _buildInfoRow(
                    Icons.shopping_bag, controller.strEbayPlan, Colors.orange),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitmentInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade600, Colors.green.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.settings, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  controller.fitmentInfoLbl.isNotEmpty
                      ? controller.fitmentInfoLbl
                      : AppLocalizations.of(context)!.dashFitInfoLb,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStatRow(
                  controller.totalPartsLbl.isNotEmpty
                      ? controller.totalPartsLbl
                      : AppLocalizations.of(context)!.dashFitInfoTlPartsLb,
                  controller.strFitInfoParts,
                ),
                _buildStatRow(
                  controller.totalFitmentLbl.isNotEmpty
                      ? controller.totalFitmentLbl
                      : AppLocalizations.of(context)!.dashFitInfoTlFitmentLb,
                  controller.strFitInfoFitment,
                ),
                _buildStatRow(
                  controller.totalPartsTypeLbl.isNotEmpty
                      ? controller.totalPartsTypeLbl
                      : AppLocalizations.of(context)!.dashFitInfoTlPartTypeLb,
                  controller.strFitInfoPartsType,
                ),
                if (controller.strIsUniversalCollectionAccess == 'yes') ...[
                  _buildStatRow(
                    controller.totalCollectionLbl.isNotEmpty
                        ? controller.totalCollectionLbl
                        : AppLocalizations.of(context)!
                            .dashFitInfoTlCollectionLb,
                    controller.strFitInfoCollection,
                  ),
                  _buildStatRow(
                    controller.totalCollectionWithoutPartsLbl.isNotEmpty
                        ? controller.totalCollectionWithoutPartsLbl
                        : AppLocalizations.of(context)!
                            .dashFitInfoTlCollectionWithoutPartLb,
                    controller.strFitInfoCollectionWithoutParts,
                  ),
                  _buildStatRow(
                    controller.totalUniversalPartsLbl.isNotEmpty
                        ? controller.totalUniversalPartsLbl
                        : AppLocalizations.of(context)!
                            .dashFitInfoTlUniversalPartLb,
                    controller.strFitInfoUniParts,
                  ),
                ],
              ],
            ),
          ),
          _buildUpdateInfo(),
        ],
      ),
    );
  }

  Widget _buildUpdateInfo() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
            ),
            child: Row(
              children: [
                const Icon(Icons.update, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    controller.updateFitmentInfoLbl.isNotEmpty
                        ? controller.updateFitmentInfoLbl
                        : AppLocalizations.of(context)!.dashUpdateFitInfoLb,
                    style: TextStyle(
                      color: Colors.orange.shade900,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                    // overflow: TextOverflow.ellipsis // No longer needed with Expanded for wrapping
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildStatRow(
                  controller.totalPartsLbl.isNotEmpty
                      ? controller.totalPartsLbl
                      : AppLocalizations.of(context)!
                          .dashUpdateFitInfoTlPartsLb,
                  controller.strUpdateFitInfoParts,
                  compact: true,
                ),
                _buildStatRow(
                  controller.totalFitmentLbl.isNotEmpty
                      ? controller.totalFitmentLbl
                      : AppLocalizations.of(context)!
                          .dashUpdateFitInfoTlFitmentLb,
                  controller.strUpdateFitInfoFitment,
                  compact: true,
                ),
                _buildStatRow(
                  controller.totalPartsTypeLbl.isNotEmpty
                      ? controller.totalPartsTypeLbl
                      : AppLocalizations.of(context)!
                          .dashUpdateFitInfoTlPartTypeLb,
                  controller.strUpdateFitInfoPartsType,
                  compact: true,
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value,
      {bool compact = false, bool isLast = false}) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: compact ? 13 : 14,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  value,
                  style: TextStyle(
                    color: Colors.blue.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 13 : 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, color: Colors.grey.shade200),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMostRecentExport() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple.shade700, Colors.purple.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.file_download, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  controller.mostRecentExportLbl.isNotEmpty
                      ? controller.mostRecentExportLbl
                      : AppLocalizations.of(context)!.dashMostRecentExportLb,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            padding: const EdgeInsets.all(12),
            itemCount: controller.mostRecentList.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = controller.mostRecentList[index];
              return _buildExportItem(
                item['ExportDate'] ?? '',
                item['ExportType'] ?? '',
                item['strFilePath'] ?? '',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildExportItem(String exportDt, String exportType, String path) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                controller.mostRecentExportDtLbl.isNotEmpty
                    ? controller.mostRecentExportDtLbl
                    : AppLocalizations.of(context)!.dashMostRecentExportDtLb,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  exportDt,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.category, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 8),
              Text(
                controller.mostRecentExportTypeLbl.isNotEmpty
                    ? controller.mostRecentExportTypeLbl
                    : AppLocalizations.of(context)!.dashMostRecentExportTypeLb,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  exportType,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpgradePlan() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      'assets/images/ic_plan_expired.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    controller.planAccountExpiredTitleLbl.isNotEmpty
                        ? controller.planAccountExpiredTitleLbl
                        : 'Your Account Has Expired',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.planAccountExpiredBodyLbl.isNotEmpty
                        ? controller.planAccountExpiredBodyLbl
                        : 'Thank you for signing up for PCFitment! We hope you have enjoyed the free trial.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          controller.upgradePlanTitleLbl.isNotEmpty
                              ? controller.upgradePlanTitleLbl
                              : 'Ready to Upgrade?',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          controller.upgradePlanBodyLbl.isNotEmpty
                              ? controller.upgradePlanBodyLbl
                              : 'Upgrading your PCFitment account is simple. Our basic plan starts just at \$15 per month for 150 SKU and includes help desk support and data submission to Amazon.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    String versionText = controller.versionLbl.isNotEmpty
        ? 'Version: ${controller.versionLbl}'
        : 'Version: ${controller.version}';

    return Obx(() => Drawer(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red.shade700, Colors.red.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                accountName: Text(
                  PreferenceUtils.getLoginUserName(),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                accountEmail: Text(PreferenceUtils.getLoginEmail()),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    PreferenceUtils.getLoginUserName()
                        .characters
                        .first
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: _buildDrawerItems(),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      versionText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.poweredByLbl,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const Text(
                            ' : ',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                          Flexible(
                            child: Text(
                              controller.poweredByNameLbl,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
  }

  List<Widget> _buildDrawerItems() {
    final items = <Widget>[
      _drawerItem(
        'assets/icon/ic_home.png',
        controller.homeLbl.isNotEmpty
            ? controller.homeLbl.value
            : AppLocalizations.of(context)!.drawerHomeLb,
        () {
          Navigator.pop(context);
          Navigation.pushReplacement(context, const DashboardPage());
        },
      ),
    ];

    if (controller.isPlanExpiredCheck == 'no') {
      items.addAll([
        _drawerItem(
          'assets/icon/ic_fitment.png',
          controller.myPartAndFitmentLbl.isNotEmpty
              ? controller.myPartAndFitmentLbl.value
              : AppLocalizations.of(context)!.drawerMyPartsAndFitmentLb,
          () {
            Navigator.pop(context);
            Navigation.push(context, const MyPatsAndFitmentPage());
          },
        ),
        _drawerItem(
          'assets/icon/ic_amazon.png',
          controller.submitToAmzLbl.isNotEmpty
              ? controller.submitToAmzLbl
              : 'Submit To Amazon',
          () {
            Navigator.pop(context);
            Navigation.push(
              context,
              SubmitToAmazonPage(
                toolbarTitle: controller.submitToAmzLbl.isNotEmpty
                    ? controller.submitToAmzLbl
                    : 'Submit To Amazon',
              ),
            );
          },
        ),
        _drawerItem(
          'assets/icon/ic_walmart.png',
          controller.submitToWallmartLbl.isNotEmpty
              ? controller.submitToWallmartLbl
              : 'Submit To Walmart',
          () {
            Navigator.pop(context);
            Navigation.push(
              context,
              SubmitToWalmartPage(
                toolbarTitle: controller.submitToWallmartLbl.isNotEmpty
                    ? controller.submitToWallmartLbl
                    : 'Submit To Walmart',
              ),
            );
          },
        ),
        _drawerItem(
          'assets/icon/ic_ebay.png',
          controller.submitToEbayLbl.isNotEmpty
              ? controller.submitToEbayLbl
              : 'Submit To eBay',
          () {
            Navigator.pop(context);
            Navigation.push(
              context,
              SubmitToeBayPage(
                toolbarTitle: controller.submitToEbayLbl.isNotEmpty
                    ? controller.submitToEbayLbl
                    : 'Submit To eBay',
              ),
            );
          },
        ),
        _drawerItem(
          'assets/icon/ic_submit_ticket.png',
          controller.submitTicketLbl,
          () {
            Navigator.pop(context);
            _launchURL(
                'https://partsconnect.zendesk.com/hc/en-us/requests/new');
          },
        ),
        _drawerItem(
          'assets/icon/ic_user.png',
          controller.myAccountLbl.isNotEmpty
              ? controller.myAccountLbl
              : AppLocalizations.of(context)!.drawerMyAccountLb,
          () {
            Navigator.pop(context);
            Navigation.push(context, const MyAccountPage());
          },
        ),
        _drawerItem(
          'assets/icon/ic_sync.png',
          controller.autoSyncLbl,
          () {
            Navigator.pop(context);
            Navigation.push(
              context,
              AutoSyncPage(toolbarTitle: controller.autoSyncLbl),
            );
          },
        ),
        _drawerItem(
          'assets/icon/ic_help.png',
          controller.helpLbl,
          () {
            Navigator.pop(context);
            Navigation.push(
              context,
              HelpPage(toolbarTitle: controller.helpLbl),
            );
          },
        ),
      ]);
    }

    items.addAll([
      _drawerItem(
        'assets/icon/ic_language.png',
        controller.languageLbl,
        () {
          Navigator.pop(context);
          _showLanguagesBottomDialog(context);
        },
      ),
      _drawerItem(
        'assets/icon/ic_logout.png',
        controller.logoutLbl.isNotEmpty
            ? controller.logoutLbl
            : AppLocalizations.of(context)!.drawerLogoutLb,
        () {
          Navigator.pop(context);
          _showLogoutBottomDialog(context);
        },
      ),
    ]);

    return items;
  }

  Widget _drawerItem(String iconPath, String title, VoidCallback onTap) {
    return ListTile(
      leading: Image.asset(
        iconPath,
        width: 24,
        height: 24,
        color: Colors.black,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15),
      ),
      onTap: onTap,
      dense: true,
    );
  }

  Future<void> _handleRefresh() async {
    await controller.multipleCall(context);
    controller.isDashContentLoading.value = true;
  }

  Future<bool> _onWillPop() async {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
      currentBackPressTime = now;
      snackBarErrorMsg(context, 'Press back again to exit app.');
      return false;
    }
    return true;
  }

  Future<void> _launchURL(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  void _showMultipleAccountBottomDialog(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Obx(() {
          String prefUseremail = PreferenceUtils.getLoginEmail();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  controller.multipleAcLbl.isNotEmpty
                      ? controller.multipleAcLbl
                      : 'Multiple Account',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: controller.users.length,
                    itemBuilder: (context, index) {
                      bool isSelectedUser =
                          controller.users[index]['useremail'] == prefUseremail;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: isSelectedUser ? 2 : 0,
                        color: isSelectedUser
                            ? Colors.green.shade50
                            : Colors.grey.shade50,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isSelectedUser ? Colors.green : Colors.red,
                            child: Text(
                              controller.users[index]['useremail'][0]
                                  .toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            controller.users[index]['useremail'],
                            style: TextStyle(
                              fontWeight: isSelectedUser
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                          trailing: isSelectedUser
                              ? const Icon(Icons.check_circle,
                                  color: Colors.green)
                              : null,
                          onTap: () {
                            if (controller.users[index]['useremail'] ==
                                PreferenceUtils.getLoginEmail()) {
                              Navigator.of(context).pop();
                            } else {
                              PreferenceUtils.setLoginUserName(
                                  controller.users[index]['username']);
                              PreferenceUtils.setLoginEmail(
                                  controller.users[index]['useremail']);
                              PreferenceUtils.setLoginPassword(
                                  controller.users[index]['password']);
                              PreferenceUtils.setLoginUserId(
                                  controller.users[index]['userid']);

                              Navigator.of(context).pop();
                              Navigation.pushReplacement(
                                  context, const DashboardPage());
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      child: Text(
                        controller.multipleAcCancelLbl.isNotEmpty
                            ? controller.multipleAcCancelLbl
                            : 'Cancel',
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(
                        controller.multipleAcAddLbl.isNotEmpty
                            ? controller.multipleAcAddLbl
                            : 'Add Account',
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        _showMultipleAddAccountBottomDialog(context);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        });
      },
    );
  }

  void _showLogoutBottomDialog(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(Icons.logout, size: 48, color: Colors.red.shade400),
              const SizedBox(height: 16),
              Text(
                controller.logoutLbl.isNotEmpty
                    ? controller.logoutLbl
                    : AppLocalizations.of(context)!.dialogTitleLogoutLb,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                controller.logoutDlContentLbl.isNotEmpty
                    ? controller.logoutDlContentLbl
                    : AppLocalizations.of(context)!.dialogMsgLogoutLb,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      child: Text(
                        controller.logoutDlNoLbl.isNotEmpty
                            ? controller.logoutDlNoLbl
                            : AppLocalizations.of(context)!.dialogBtnNoLogoutLb,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        controller.logoutDlYesLbl.isNotEmpty
                            ? controller.logoutDlYesLbl
                            : AppLocalizations.of(context)!
                                .dialogBtnYesLogoutLb,
                      ),
                      onPressed: () async {
                        var logout = controller.logout(context);
                        logout.then((onValue) async {
                          await DatabaseHelperNew.instance
                              .deleteTable(DatabaseHelperNew.multipleUserTable);
                          Navigation.pushRemoveUntil(
                              context, const LoginPage());
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMultipleAddAccountBottomDialog(BuildContext context) {
    bool obscured = true;
    String userNameErrorMsg = '';
    String passwordErrorMsg = '';

    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            controller.userNameController.addListener(() {
              if (controller.userNameController.text.isNotEmpty) {
                setState(() => userNameErrorMsg = '');
              }
            });
            controller.passwordController.addListener(() {
              if (controller.passwordController.text.isNotEmpty) {
                setState(() => passwordErrorMsg = '');
              }
            });

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Text(
                    controller.addMultipleAcLbl.isNotEmpty
                        ? controller.addMultipleAcLbl
                        : 'Add Multiple Account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: controller.userNameController,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: controller.addMultipleAcUserEmailLbl.isNotEmpty
                          ? controller.addMultipleAcUserEmailLbl
                          : AppLocalizations.of(context)!.loginUserNameLb,
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      errorText:
                          userNameErrorMsg.isNotEmpty ? userNameErrorMsg : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller.passwordController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      errorText:
                          passwordErrorMsg.isNotEmpty ? passwordErrorMsg : null,
                      labelText: controller.addMultipleAcPasswordLbl.isNotEmpty
                          ? controller.addMultipleAcPasswordLbl
                          : AppLocalizations.of(context)!.loginPasswordLb,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscured
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(() => obscured = !obscured),
                      ),
                    ),
                    obscureText: obscured,
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => Visibility(
                      visible: controller.addACAPIErrorMSg.value.isNotEmpty,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          controller.addACAPIErrorMSg.value,
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Obx(() => Visibility(
                      visible: controller.addACAPIErrorMSg.isNotEmpty,
                      child: const SizedBox(height: 16))),
                  Obx(
                    () => CustomButton(
                      buttonText: controller.addMultipleAcBtnLbl.isNotEmpty
                          ? controller.addMultipleAcBtnLbl
                          : 'Add Another Account',
                      onPressed: () {
                        if (controller.userNameController.text.isEmpty) {
                          setState(() =>
                              userNameErrorMsg = "Please enter user name.");
                        } else if (controller.passwordController.text.isEmpty) {
                          setState(() =>
                              passwordErrorMsg = "Please enter password.");
                        } else {
                          controller.isAddAnotherACLoading.value = true;
                          controller.isDisable.value = true;
                          controller.useDioLoginAPICall(context);
                        }
                      },
                      isLoading: controller.isAddAnotherACLoading.value,
                      isDisable: controller.isDisable.value,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLanguagesBottomDialog(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      isDismissible: false,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        String prefLang = PreferenceUtils.getSystemLangCode();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                controller.selectLanguageLbl.isNotEmpty
                    ? controller.selectLanguageLbl
                    : 'Selected Languages',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.languagesList.length,
                  itemBuilder: (context, index) {
                    bool isSelectedUser = controller.languagesList[index]
                                ['LanguageCode']
                            .toString()
                            .toLowerCase() ==
                        prefLang;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: isSelectedUser ? 2 : 0,
                      color: isSelectedUser
                          ? Colors.blue.shade50
                          : Colors.grey.shade50,
                      child: ListTile(
                        title: Text(
                          controller.languagesList[index]['LanguageName'],
                          style: TextStyle(
                            fontWeight: isSelectedUser
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelectedUser
                            ? const Icon(Icons.check_circle, color: Colors.blue)
                            : null,
                        onTap: () async {
                          if (controller.languagesList[index]['LanguageCode']
                                  .toString()
                                  .toLowerCase() ==
                              PreferenceUtils.getSystemLangCode()) {
                            Navigator.pop(context);
                          } else {
                            EasyLoading.show(
                                status: 'Please wait, refreshing your data...');
                            PreferenceUtils.setSystemLangCode(controller
                                .languagesList[index]['LanguageCode']
                                .toString()
                                .toLowerCase());

                            final success = await controller
                                .languagesDetailsAPICall(context);

                            if (success && context.mounted) {
                              await controller.dataLableFetch();
                              setState(() {});
                            }
                            Navigator.pop(context);
                            EasyLoading.dismiss(animation: true);
                          }
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
