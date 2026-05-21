import 'dart:async';
import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:pcfitment/api/my_parts_and_fitment_api.dart';
import 'package:pcfitment/apihandle/app_exceptions.dart';
import 'package:pcfitment/component/language.dart';
import 'package:pcfitment/component/msg_show.dart';
import 'package:pcfitment/screen/my_fitment_info.dart';
import 'package:pcfitment/utils/constants.dart';
import 'package:pcfitment/utils/network.dart';
import 'package:pcfitment/utils/preference_utils.dart';
import 'package:pcfitment/widgets/navigation.dart';
import 'package:pcfitment/widgets/snackbar.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

class MyPatsAndFitmentPage extends StatefulWidget {
  const MyPatsAndFitmentPage({super.key});

  @override
  State<MyPatsAndFitmentPage> createState() => _MyPatsAndFitmentPageState();
}

class _MyPatsAndFitmentPageState extends State<MyPatsAndFitmentPage> {
  // Data
  final List<dynamic> _partsList = [];
  int _currentPage = 1;
  int _totalPages = 0;

  // Controllers
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  // State
  bool _isLoading = false;
  bool? _internetConnectionCheck;

  String _filterType = '1'; // 1 = All, 2 = Errors
  String _searchValue = '';

  // Labels
  final Map<String, String> _labels = {};

  @override
  void initState() {
    super.initState();
    _initializeData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _initializeData() async {
    await _loadLabels();
    await _checkInternetAndFetch();
  }

  Future<void> _loadLabels() async {
    final labels = {
      'myPartFitment': 'My Parts Fitment',
      'search': 'Search',
      'allParts': 'All Parts',
      'partsError': 'Parts With Error',
      'partNo': 'Part No',
      'ptName': 'PT Name',
      'asin': 'ASIN',
      'ptId': 'PT ID',
      'brandId': 'Brand ID',
      'total': 'Total',
      'saved': 'Saved',
      'error': 'Error',
      'internetTitle': 'Internet Title',
      'internetMsg': 'Internet Message',
      'retry': 'Retry',
    };

    for (var entry in labels.entries) {
      _labels[entry.key] = await LanguageChange().strTranslatedValue(entry.value);
    }

    if (mounted) setState(() {});
  }

  Future<void> _checkInternetAndFetch() async {
    final hasInternet = await Network.isConnected();
    if (mounted) {
      setState(() {
        _internetConnectionCheck = hasInternet;
      });
      if (hasInternet) _fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: Text(
        _labels['myPartFitment']?.isNotEmpty == true ? _labels['myPartFitment']! : "",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_internetConnectionCheck == false) {
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: _labels['retry']?.isNotEmpty == true ? _labels['retry']! : 'Retry',
        msgText: _labels['internetTitle']?.isNotEmpty == true ? _labels['internetTitle']! : Constants.networkTitleMsg,
        additionalText: _labels['internetMsg']?.isNotEmpty == true ? _labels['internetMsg']! : Constants.networkMsg,
        onPressed: () => Navigation.pushReplacement(context, const MyPatsAndFitmentPage()),
      );
    }

    return Column(
      children: [
        _buildSearchAndFilter(),
        Expanded(child: _buildPartsList()),
      ],
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Search Field - Expanded
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300, width: 0.5),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: _labels['search']?.isNotEmpty == true ? _labels['search']! : 'Search...',
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade600, size: 18),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(Icons.clear, color: Colors.grey.shade600, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filter Dropdown - Compact
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300, width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _filterType,
                icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade700, size: 18),
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                items: [
                  DropdownMenuItem(
                    value: '1',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.list_alt, size: 16, color: Colors.blue.shade700),
                        const SizedBox(width: 6),
                        Text(_labels['allParts']?.isNotEmpty == true ? _labels['allParts']! : 'All Parts'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: '2',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline, size: 16, color: Colors.red.shade700),
                        const SizedBox(width: 6),
                        Text(_labels['partsError']?.isNotEmpty == true ? _labels['partsError']! : 'Errors'),
                      ],
                    ),
                  ),
                ],
                onChanged: _onFilterChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartsList() {
    if (_partsList.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'No parts found',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Try adjusting your search or filter',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      itemCount: _partsList.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _partsList.length) {
          return _buildLoadingIndicator();
        }
        return _buildPartCard(_partsList[index], index);
      },
    );
  }

  Widget _buildPartCard(dynamic part, int index) {
    final isAmazonFit = (part['IsAmazonFit']?.toString().toLowerCase() == 'true');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade500, width: 0.5),
        boxShadow: const [
          // You can adjust shadow properties if needed
        ],
      ),
      child: InkWell(
        onTap: () => _navigateToDetails(part),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Part Number + Amazon Fit Badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _labels['partNo'] ?? 'Part',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildScrollableText(
                      part['PartNumber'] ?? '',
                      const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                      height: 14,
                    ),
                  ),
                  if (isAmazonFit) ...[
                    const SizedBox(width: 4),
                    Image.asset(
                      'assets/images/ic_amzon_fit.png',
                      height: 13,
                      fit: BoxFit.fitHeight,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),

              // Part Type Name
              Row(
                children: [
                  Icon(Icons.category_outlined, size: 13, color: Colors.purple.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _buildScrollableText(
                      part['PartTypeName'] ?? '',
                      TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.bold),
                      height: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // ASIN, PT ID, Brand ID in compact row
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildCompactInfoChip(
                      _labels['asin'] ?? 'ASIN',
                      part['ASIN'] ?? 'N/A',
                      isClickable: (part['ASIN'] ?? '').isNotEmpty,
                      onTap: () => _launchAsin(part['ASIN'] ?? ''),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 4,
                    child: _buildCompactInfoChip(
                      _labels['ptId'] ?? 'PT',
                      part['PartTerminologyID']?.toString() ?? '',
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 4,
                    child: _buildCompactInfoChip(
                      _labels['brandId'] ?? 'BR',
                      part['BrandID']?.toString() ?? '',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Stats row - Total, Saved, Error
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildStatBadge(
                      _labels['total'] ?? 'T',
                      part['Fitmentsnum']?.toString() ?? '0',
                      Colors.blue.shade600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 4,
                    child: _buildStatBadge(
                      _labels['saved'] ?? 'S',
                      part['SavedFitmentsCount']?.toString() ?? '0',
                      Colors.green.shade600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 4,
                    child: _buildStatBadge(
                      _labels['error'] ?? 'E',
                      part['ErrorFitmentsCount']?.toString() ?? '0',
                      Colors.red.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollableText(String text, TextStyle style, {double height = 15}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(maxWidth: constraints.maxWidth);
        final bool overflows = textPainter.size.width > constraints.maxWidth - 10;

        if (overflows) {
          return SizedBox(
            height: height,
            child: Marquee(
              text: text,
              style: style,
              scrollAxis: Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              blankSpace: 20.0,
              velocity: 50.0,
              pauseAfterRound: const Duration(seconds: 1),
              startPadding: 10.0,
            ),
          );
        } else {
          return Text(text, style: style);
        }
      },
    );
  }

  Widget _buildCompactInfoChip(String label, String value, {bool isClickable = false, VoidCallback? onTap}) {
    final widget = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 9,
                color: isClickable ? Colors.blue.shade700 : Colors.black87,
                fontWeight: FontWeight.w500,
                decoration: isClickable ? TextDecoration.underline : null,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );

    if (isClickable && onTap != null) {
      return GestureDetector(onTap: onTap, child: widget);
    }
    return widget;
  }

  Widget _buildStatBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black, width:1),
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Part Number badge + text
                    Row(
                      children: [
                        Container(
                          width: 35,
                          height: 17, // Matches padding of real badge
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Part Type Name with icon
                    Row(
                      children: [
                        Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: Colors.white, // Circle for icon
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: 13,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // ASIN, PT ID, Brand ID row
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            height: 24, // Matches _buildCompactInfoChip
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Stats badges row
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            height: 22, // Matches _buildStatBadge
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 4,
                          child: Container(
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Event Handlers
  void _onSearchChanged(String text) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _partsList.clear();
        _currentPage = 1;
        _searchValue = text.trim().toLowerCase();
      });
      _fetchData();
    });
  }

  void _onFilterChanged(String? value) {
    if (value == null || value == _filterType) return;

    setState(() {
      _partsList.clear();
      _currentPage = 1;
      _filterType = value;
      _searchValue = '';
      _searchController.clear();
    });
    FocusScope.of(context).unfocus();
    _fetchData();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9 && !_isLoading && _currentPage < _totalPages) {
      _loadMoreData();
    }
  }

  // Data Operations
  Future<void> _fetchData() async {
    if (!await Network.isConnected()) {
      if (mounted) snackBarErrorMsg(context, Constants.networkMsg);
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final response = await MyPartsAndFitmentAPI.getMyPartsAndFitmentAPICall(
        context,
        _currentPage.toString(),
        _filterType,
        _searchValue,
        PreferenceUtils.getLoginUserId(),
      );

      if (!mounted) return;

      if (response['StatusCode'] == 200) {
        setState(() {
          _totalPages = response['totalPages'] ?? 0;
          _partsList.addAll(response['data']['MyPartsAndFitmentList'] ?? []);
        });
      } else if (response['StatusCode'] == 204) {
        snackBarErrorMsg(context, response['Message'] ?? 'No data found');
      }
    } on FetchDataException catch (e) {
      if (mounted) snackBarErrorMsg(context, e.message ?? 'Failed to fetch data');
    } on ApiNotRespondingException catch (e) {
      if (mounted) snackBarErrorMsg(context, e.message ?? 'Server not responding');
    } catch (e) {
      if (mounted) _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoading || _currentPage >= _totalPages) return;

    _currentPage++;
    await _fetchData();
  }

  void _navigateToDetails(dynamic part) {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyPartsAndFitmentInfoPage(
          partNumber: part['PartNumber'] ?? '',
          partTypeName: part['PartTypeName'] ?? '',
          asin: part['ASIN'] ?? '',
          partTerminologyID: part['PartTerminologyID']?.toString() ?? '',
          brandID: part['BrandID']?.toString() ?? '',
          manufactureLabel: part['ManufactureLabel'] ?? '',
          partDescription: part['PartDescription'] ?? '',
          fitments: part['Fitmentsnum']?.toString() ?? '',
          partID: part['ID']?.toString() ?? '',
          ParentPart: part['ParentPart']?.toString() ?? '',
          savedFitmentsCount: part['SavedFitmentsCount']?.toString() ?? '',
          errorFitmentsCount: part['ErrorFitmentsCount']?.toString() ?? '',
        ),
      ),
    );
  }

  Future<void> _launchAsin(String asin) async {
    if (asin.isEmpty) {
      snackBarErrorMsg(context, 'No ASIN found.');
      return;
    }

    final url = 'https://www.amazon.com/dp/$asin';
    try {
      if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      if (mounted) snackBarErrorMsg(context, 'Failed to open Amazon link');
    }
  }

  void _handleError(dynamic error) {
    String message = 'An unexpected error occurred';

    if (error is BadRequestException) {
      message = error.message ?? message;
    } else if (error is TimeOutException) {
      message = 'Request timed out';
    } else if (error is FetchDataException) {
      message = error.message ?? 'Failed to fetch data';
    } else if (error is ApiNotRespondingException) {
      message = 'Server is not responding';
    } else if (error is UnAuthorizedException) {
      message = 'Unauthorized request';
    }

    if (mounted) snackBarErrorMsg(context, message);
  }
}