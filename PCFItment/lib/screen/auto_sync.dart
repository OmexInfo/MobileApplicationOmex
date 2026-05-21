import 'dart:async'; // For Timer in debouncing
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Optional: For Haptic feedback if needed (e.g., on toggle)
import 'package:pcfitment/apihandle/dio_client.dart';
import 'package:pcfitment/component/internet_connection_manager.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/utils/url.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';

import '../apihandle/app_exceptions.dart';

class AutoSyncPage extends StatefulWidget {
  final String toolbarTitle;

  const AutoSyncPage({
    super.key,
    required this.toolbarTitle,
  });

  @override
  State<AutoSyncPage> createState() => _AutoSyncPageState();
}

class _AutoSyncPageState extends State<AutoSyncPage> {
  String titleLbl = '';
  String firstContentLbl = '';
  String secondContentLbl = '';
  String thirdContentLbl = '';
  String fourthContentLbl = '';
  String titleContentLbl = '';

  String internetTitleLbl = '';
  String internetMsgLbl = '';
  String retryBtnLbl = '';

  bool isGetMyDetailsLoading = false;
  bool isUpdating = false; // For toggle updates

  InternetConnectionManager internetConnectionManager = InternetConnectionManager();
  bool? internetConnectionCheck;

  // Marketplace states
  final Map<String, bool> _marketplaceStates = {
    'amazon': false,
    'walmart': false,
    'ebay': false,
  };
  final Map<String, bool> _marketplaceAccess = {
    'amazon': false,
    'walmart': false,
    'ebay': false,
  };

  // Marketplace config for dynamic UI
  final List<Map<String, dynamic>> _marketplaces = [
    {'key': 'amazon', 'asset': 'assets/images/ic_amazon.png', 'label': 'Amazon Auto Sync'},
    {'key': 'walmart', 'asset': 'assets/images/ic_walmart.png', 'label': 'Walmart Auto Sync'},
    {'key': 'ebay', 'asset': 'assets/images/ic_eBay.png', 'label': 'eBay Auto Sync'},
  ];

  Timer? _debounceTimer; // For debouncing toggle changes

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await dataLabelFetch();
    await _checkInternetAndFetch();
  }

  Future<void> _checkInternetAndFetch() async {
    final hasInternet = await Network.isConnected();
    if (mounted) {
      setState(() {
        internetConnectionCheck = hasInternet;
      });
      if (hasInternet) {
        await _fetchAutoSyncData();
      }
    }
  }

  Future<void> _fetchAutoSyncData() async {
    setState(() => isGetMyDetailsLoading = true);
    try {
      await getAutoSyncAPICall();
    } finally {
      if (mounted) setState(() => isGetMyDetailsLoading = false);
    }
  }

  // Generic toggle handler
  void _onToggleChanged(String marketplaceKey, bool value) {
    if (isUpdating) return; // Prevent during ongoing update

    // Debounce to avoid rapid calls
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (mounted) {
        setState(() {
          _marketplaceStates[marketplaceKey] = value;
        });
        await _submitAutoSyncUpdate();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _buildMainContent(),
    );
  }

  Widget _buildMainContent() {
    if (internetConnectionCheck == null) {
      return _buildLoadingIndicator();
    } else if (!internetConnectionCheck!) {
      return _buildNoInternetWidget();
    } else {
      return _buildSuccessContent();
    }
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
        strokeWidth: 3,
      ),
    );
  }

  Widget _buildNoInternetWidget() {
    return CustomMsgShow(
      imagePath: 'assets/images/ic_no_internet.png',
      buttonText: retryBtnLbl.isNotEmpty ? retryBtnLbl : 'Retry',
      msgText: internetTitleLbl.isNotEmpty ? internetTitleLbl : Constants.networkTitleMsg,
      additionalText: internetMsgLbl.isNotEmpty ? internetMsgLbl : Constants.networkMsg,
      onPressed: () => Navigation.pushReplacement(
        context,
        AutoSyncPage(toolbarTitle: titleLbl.isNotEmpty ? titleLbl : widget.toolbarTitle),
      ),
    );
  }

  Widget _buildSuccessContent() {
    return isGetMyDetailsLoading
        ? Center(
      child: Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          strokeWidth: 3,
        ),
      ),
    )
        : SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(),
          const SizedBox(height: 20),
          const Divider(thickness: 1, color: Colors.grey),
          const SizedBox(height: 20),
          ..._buildMarketplaceToggles(),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.teal.withOpacity(0.05), Colors.transparent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.teal.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titleContentLbl.isNotEmpty ? titleContentLbl : 'Auto Submission Fitment Data Across Marketplaces.',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildBulletPoint(firstContentLbl.isNotEmpty ? firstContentLbl : 'We are excited to introduce our new Auto Synchronization Fitment function.'),
            _buildBulletPoint(secondContentLbl.isNotEmpty ? secondContentLbl : 'You need to add parts & Fitment in PCFitment.'),
            _buildBulletPoint(thirdContentLbl.isNotEmpty ? thirdContentLbl : 'The system will automatically submit recent changed fitment in the relevant marketplace within 24 hours. (Amazon, eBay, and Walmart)'),
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 8),
              child: Text(
                fourthContentLbl.isNotEmpty ? fourthContentLbl : 'Take advantage of our Auto Synchronization Fitment tool to elevate your marketplace performance.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 6, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black87))),
        ],
      ),
    );
  }

  List<Widget> _buildMarketplaceToggles() {
    return _marketplaces.map((marketplace) {
      final key = marketplace['key'] as String;
      final isVisible = _marketplaceAccess[key] ?? false;
      if (!isVisible) return const SizedBox.shrink();

      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: ListTile(
          leading: Image.asset(
            marketplace['asset'] as String,
            width: 40,
            height: 40,
            fit: BoxFit.contain,
            semanticLabel: '${marketplace['label']} icon',
          ),
          title: Text(
            marketplace['label'] as String,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
          ),
          trailing: isUpdating
              ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor.withOpacity(0.7)),
                ),
              ),
              const SizedBox(width: 8),
            ],
          )
              : Switch.adaptive(
            value: _marketplaceStates[key] ?? false,
            onChanged: isUpdating ? null : (value) => _onToggleChanged(key, value),
            activeColor: Theme.of(context).primaryColor,
            activeTrackColor: Theme.of(context).primaryColor.withOpacity(0.3),
            inactiveThumbColor: Colors.grey[400],
            inactiveTrackColor: Colors.grey[200],
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onTap: isUpdating ? null : () => _onToggleChanged(key, !(_marketplaceStates[key] ?? false)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      );
    }).toList();
  }

  Future<void> dataLabelFetch() async {
    firstContentLbl = await LanguageChange().strTranslatedValue('AutoSync_Label1') ?? '';
    secondContentLbl = await LanguageChange().strTranslatedValue('AutoSync_Label2') ?? '';
    thirdContentLbl = await LanguageChange().strTranslatedValue('AutoSync_Label3') ?? '';
    fourthContentLbl = await LanguageChange().strTranslatedValue('AutoSync_Label4') ?? '';
    titleContentLbl = await LanguageChange().strTranslatedValue('AutoSync_Header') ?? '';

    internetTitleLbl = await LanguageChange().strTranslatedValue('Internet Title') ?? '';
    internetMsgLbl = await LanguageChange().strTranslatedValue('Internet Message') ?? '';
    retryBtnLbl = await LanguageChange().strTranslatedValue('Retry') ?? '';

    if (mounted) setState(() {});
  }

  bool convertToBool(dynamic value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is int) return value == 1;
    if (value is double) return value == 1.0;
    return false;
  }

  Future<void> getAutoSyncAPICall() async {
    Map<String, dynamic> param = {
      'tenantID': PreferenceUtils.getLoginUserId(),
    };

    try {
      final value = await DioClient().getQueryParam(getAutoSyncUrl, queryParams: param);
      if (value['StatusCode'] == 200 && value['data'] != null && (value['data'] as List).isNotEmpty) {
        final data = value['data'][0];
        if (mounted) {
          setState(() {
            _marketplaceAccess['amazon'] = convertToBool(data['IsAmazonAccess']);
            _marketplaceStates['amazon'] = convertToBool(data['IsAmazonAutoSync']);
            _marketplaceAccess['walmart'] = convertToBool(data['IsWalmartAccess']);
            _marketplaceStates['walmart'] = convertToBool(data['IsWalmartAutoSync']);
            _marketplaceAccess['ebay'] = convertToBool(data['IseBayAccess']);
            _marketplaceStates['ebay'] = convertToBool(data['IseBayAutoSync']);
          });
        }
      } else {
        _showError(value?['Message'] ?? 'Invalid response from server');
      }
    } catch (error) {
      _handleError(error);
    }
  }

  Future<void> _submitAutoSyncUpdate() async {
    if (!await Network.isConnected()) {
      _showError(Constants.networkMsg);
      if (mounted) setState(() => isUpdating = false);
      return;
    }

    if (!mounted) return;

    setState(() => isUpdating = true);
    FocusScope.of(context).unfocus();
    Map<String, dynamic> param = {
      'IsAmazonAccess': (_marketplaceAccess['amazon'] ?? false).toString(),
      'IsAmazonAutoSync': (_marketplaceAccess['amazon'] ?? false).toString(),
      'IsWalmartAccess': (_marketplaceAccess['walmart'] ?? false).toString(),
      'IsWalmartAutoSync': (_marketplaceAccess['walmart'] ?? false).toString(),
      'IseBayAccess': (_marketplaceAccess['ebay'] ?? false).toString(),
      'IseBayAutoSync': (_marketplaceAccess['ebay'] ?? false).toString(),
      'tenantID': PreferenceUtils.getLoginUserId(),
    };

    try {
      final value = await DioClient().post(submitAutoSyncUrl, param);
      if (value['StatusCode'] == 200 && value['Status'] == 'OK') {
        // Success - show feedback
        _showSuccess(value['Message'] ?? 'Auto Sync updated successfully');
      } else {
        _showError(value?['Message'] ?? 'Invalid response from server');
        // Revert the state on error
        // Note: In a real app, you might want to refetch data instead of reverting
      }
    } catch (error) {
      _handleError(error);
      // Revert the state on error (optional, based on UX needs)
    } finally {
      if (mounted) setState(() => isUpdating = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      snackBarErrorMsg(context, message);
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      snackBarSuccessMsg(context, message); // Assuming you have this helper; otherwise, use snackBarErrorMsg with green theme
    }
  }

  void _handleError(dynamic error) {
    debugPrint('AutoSync Error: $error'); // Log for debugging

    if (error is BadRequestException) {
      _showError(error.message ?? 'Bad request');
    } else if (error is TimeOutException) {
      _showError(error.message ?? 'Request timed out');
    } else if (error is FetchDataException) {
      _showError(error.message ?? 'Failed to fetch data');
    } else if (error is ApiNotRespondingException) {
      _showError('Server is not responding. Please try again.');
    } else if (error is UnAuthorizedException) {
      _showError('Unauthorized access. Please log in again.');
    } else if (error is SocketException) {
      _showError('Network error: ${error.message ?? 'Connection failed'}');
    } else {
      _showError('An unexpected error occurred. Please try again.');
    }
  }
}