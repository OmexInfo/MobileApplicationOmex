import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/data/dashboard/casting_criteria_model.dart';
import 'package:prosis_pro/data/dashboard/casting_type_model.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/l10n/l10n_extensions.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:prosis_pro/ui/dashboard/widgets/dashboard_language_sheet.dart';
import 'package:prosis_pro/ui/dashboard/widgets/dashboard_shell_navigation.dart';
import 'package:prosis_pro/ui/engine_spec/engine_spec_details_screen.dart';
import 'package:prosis_pro/widgets/widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  final ScrollController _scrollController = ScrollController();
  String _selectedUnit = 'inc';
  bool _isDrawerExpanded = true; // For tablet/web view

  List<DashboardNavMenuItem> _navMenuItems(BuildContext context) {
    final l = context.l10n;
    return [
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.house),
        title: l.dashToolBarTitle,
        route: AppRoutes.dashboard,
      ),
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.bookOpen),
        title: l.navEngineSpec,
        route: AppRoutes.enginespec,
      ),
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.thumbtack),
        title: l.navBulletin,
        route: AppRoutes.bulletinsearch,
      ),
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.inbox),
        title: l.navShopCounter,
        route: AppRoutes.shopcounter,
      ),
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.gear),
        title: l.navShopTools,
        route: AppRoutes.shoptools,
      ),
      DashboardNavMenuItem(
        icon: FaIcon(FontAwesomeIcons.bookOpen),
        title: l.navEngineArticle,
        route: AppRoutes.enginearticle,
      ),
    ];
  }

  String? selectedMake;
  String? selectedModel;
  String? selectedYear;
  String? selectedVIN;
  String? selectedLiter;
  String? selectedCID;
  String? selectedEngineCode;
  String? selectedCyl;
  String? selectedFuel;
  String? selectedSection;
  String? selectedDescription;
  String? selectedAdvancedMake;
  bool _isChecked = false;
  bool _isAdvancedSearchVisible = false;
  bool _isCastingSearchVisible = false;
  String? _filtersError;
  bool _makeLoading = false;
  String? _makeError;
  List<String> _makeOptions = const ['—'];
  bool _modelLoading = false;
  String? _modelError;
  List<String> _modelOptions = const ['—'];
  bool _yearLoading = false;
  String? _yearError;
  List<String> _yearOptions = const ['—'];
  bool _vinLoading = false;
  String? _vinError;
  List<String> _vinOptions = const ['—'];
  bool _literLoading = false;
  String? _literError;
  List<String> _literOptions = const ['—'];
  bool _engineCodeLoading = false;
  String? _engineCodeError;
  List<String> _engineCodeOptions = const ['—'];
  bool _cylLoading = false;
  String? _cylError;
  List<String> _cylOptions = const ['—'];
  bool _fuelLoading = false;
  String? _fuelError;
  List<String> _fuelOptions = const ['—'];
  bool _cidLoading = false;
  String? _cidError;
  List<String> _cidOptions = const ['—'];
  bool _sectionLoading = false;
  String? _sectionError;
  List<String> _sectionOptions = const ['—'];
  bool _descriptionLoading = false;
  String? _descriptionError;
  List<String> _descriptionOptions = const ['—'];
  bool _castingCriteriaLoading = false;
  String? _castingCriteriaError;
  List<CastingCriteriaItem> _castingCriteriaOptions = const [];
  bool _castingTypeLoading = false;
  String? _castingTypeError;
  List<CastingTypeItem> _castingTypeOptions = const [];
  String? selectedCastingCriteria;
  String? selectedCastingType;
  final TextEditingController _measurementController = TextEditingController();
  final TextEditingController _castingNumberController =
      TextEditingController();
  final GlobalKey _advancedSearchKey = GlobalKey();
  final GlobalKey _castingSearchKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadDashboardFilters();
    _loadMakeOptions();
  }

  Future<void> _loadDashboardFilters() async {
    setState(() {
      _filtersError = null;
    });
    try {
      await AppServices.dashboardRepository.fetchSelectOptions();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _filtersError = e.toString();
      });
    }
  }

  Future<void> _loadMakeOptions() async {
    if (_makeLoading) return;
    setState(() {
      _makeLoading = true;
      _makeError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchMakeOptions();
      if (!mounted) return;
      setState(() {
        _makeOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedMake != null && !_makeOptions.contains(selectedMake)) {
          selectedMake = null;
        }
        _makeLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _makeError = e.toString();
        _makeOptions = const ['—'];
        _makeLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _makeError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadModelOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_modelLoading) return;
    setState(() {
      _modelLoading = true;
      _modelError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchModelOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _modelOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedModel != null && !_modelOptions.contains(selectedModel)) {
          selectedModel = null;
        }
        _modelLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _modelError = e.toString();
        _modelOptions = const ['—'];
        _modelLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _modelError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadYearOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_yearLoading) return;
    setState(() {
      _yearLoading = true;
      _yearError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchYearOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _yearOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedYear != null && !_yearOptions.contains(selectedYear)) {
          selectedYear = null;
        }
        _yearLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _yearError = e.toString();
        _yearOptions = const ['—'];
        _yearLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _yearError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadVinOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_vinLoading) return;
    setState(() {
      _vinLoading = true;
      _vinError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchVinOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _vinOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedVIN != null && !_vinOptions.contains(selectedVIN)) {
          selectedVIN = null;
        }
        _vinLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _vinError = e.toString();
        _vinOptions = const ['—'];
        _vinLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _vinError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadLiterOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_literLoading) return;
    setState(() {
      _literLoading = true;
      _literError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchLiterOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _literOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedLiter != null && !_literOptions.contains(selectedLiter)) {
          selectedLiter = null;
        }
        _literLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _literError = e.toString();
        _literOptions = const ['—'];
        _literLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _literError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadEngineCodeOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_engineCodeLoading) return;
    setState(() {
      _engineCodeLoading = true;
      _engineCodeError = null;
    });
    try {
      final options = await AppServices.dashboardRepository
          .fetchEngineCodeOptions(make: make);
      if (!mounted) return;
      setState(() {
        _engineCodeOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedEngineCode != null &&
            !_engineCodeOptions.contains(selectedEngineCode)) {
          selectedEngineCode = null;
        }
        _engineCodeLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _engineCodeError = e.toString();
        _engineCodeOptions = const ['—'];
        _engineCodeLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _engineCodeError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadCylOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_cylLoading) return;
    setState(() {
      _cylLoading = true;
      _cylError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchCylOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _cylOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedCyl != null && !_cylOptions.contains(selectedCyl)) {
          selectedCyl = null;
        }
        _cylLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cylError = e.toString();
        _cylOptions = const ['—'];
        _cylLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _cylError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadFuelOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_fuelLoading) return;
    setState(() {
      _fuelLoading = true;
      _fuelError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchFuelOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _fuelOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedFuel != null && !_fuelOptions.contains(selectedFuel)) {
          selectedFuel = null;
        }
        _fuelLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fuelError = e.toString();
        _fuelOptions = const ['—'];
        _fuelLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _fuelError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadCidOptions() async {
    final make = selectedMake?.trim();
    if (make == null || make.isEmpty) return;
    if (_cidLoading) return;
    setState(() {
      _cidLoading = true;
      _cidError = null;
    });
    try {
      final options = await AppServices.dashboardRepository.fetchCidOptions(
        make: make,
      );
      if (!mounted) return;
      setState(() {
        _cidOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedCID != null && !_cidOptions.contains(selectedCID)) {
          selectedCID = null;
        }
        _cidLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cidError = e.toString();
        _cidOptions = const ['—'];
        _cidLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _cidError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadSectionOptions() async {
    if (_sectionLoading) return;
    setState(() {
      _sectionLoading = true;
      _sectionError = null;
    });
    try {
      final options = await AppServices.dashboardRepository
          .fetchAdvancedSections();
      if (!mounted) return;
      setState(() {
        _sectionOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedSection != null &&
            !_sectionOptions.contains(selectedSection)) {
          selectedSection = null;
        }
        _sectionLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sectionError = e.toString();
        _sectionOptions = const ['—'];
        _sectionLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _sectionError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadDescriptionOptions() async {
    final section = selectedSection?.trim();
    if (section == null || section.isEmpty) return;
    if (_descriptionLoading) return;
    setState(() {
      _descriptionLoading = true;
      _descriptionError = null;
    });
    try {
      final options = await AppServices.dashboardRepository
          .fetchAdvancedDescriptions(section: section);
      if (!mounted) return;
      setState(() {
        _descriptionOptions = options.isNotEmpty ? options : const ['—'];
        if (selectedDescription != null &&
            !_descriptionOptions.contains(selectedDescription)) {
          selectedDescription = null;
        }
        _descriptionLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _descriptionError = e.toString();
        _descriptionOptions = const ['—'];
        _descriptionLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _descriptionError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadCastingCriteriaOptions() async {
    if (_castingCriteriaLoading) return;
    setState(() {
      _castingCriteriaLoading = true;
      _castingCriteriaError = null;
    });
    try {
      final options = await AppServices.dashboardRepository
          .fetchCastingCriteriaOptions();
      if (!mounted) return;
      setState(() {
        _castingCriteriaOptions = options;
        if (selectedCastingCriteria != null &&
            !_castingCriteriaOptions
                .map((item) => item.value)
                .contains(selectedCastingCriteria)) {
          selectedCastingCriteria = null;
        }
        _castingCriteriaLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _castingCriteriaError = e.toString();
        _castingCriteriaOptions = const [];
        _castingCriteriaLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _castingCriteriaError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  Future<void> _loadCastingTypeOptions() async {
    if (_castingTypeLoading) return;
    setState(() {
      _castingTypeLoading = true;
      _castingTypeError = null;
    });
    try {
      final options = await AppServices.dashboardRepository
          .fetchCastingTypeOptions();
      if (!mounted) return;
      setState(() {
        _castingTypeOptions = options;
        if (selectedCastingType != null &&
            !_castingTypeOptions
                .map((item) => item.value)
                .contains(selectedCastingType)) {
          selectedCastingType = null;
        }
        _castingTypeLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _castingTypeError = e.toString();
        _castingTypeOptions = const [];
        _castingTypeLoading = false;
      });
      if (mounted) {
        context.showAppSnackBar(
          _castingTypeError ?? context.l10n.loginSnackFailed,
          variant: AppSnackBarVariant.error,
        );
      }
    }
  }

  void _scrollToSection(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
    });
  }

  @override
  void dispose() {
    _measurementController.dispose();
    _castingNumberController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _isTabletOrWeb(BuildContext context) {
    return MediaQuery.of(context).size.width >= 768;
  }

  Future<void> _showLanguageMenu(BuildContext context) {
    return showDashboardLanguageSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = _isTabletOrWeb(context);
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double headerHeight = kToolbarHeight + statusBarHeight + 60;

    return SafeArea(
      top: false,
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (didPop) return;
          final shouldExit = await _showExitPopup();
          if (shouldExit) {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          // Only show drawer for mobile view
          drawer: !isTablet
              ? DashboardMobileDrawer(
                  items: _navMenuItems(context),
                  selectedIndex: _selectedIndex,
                  onItemTap: (item, index) => openDashboardRoute(context, item),
                  onLogout: _showLogoutDialog,
                )
              : null,
          body: Row(
            children: [
              // Persistent sidebar for tablet/web
              if (isTablet)
                DashboardPersistentSidebar(
                  isExpanded: _isDrawerExpanded,
                  onToggleExpanded: () =>
                      setState(() => _isDrawerExpanded = !_isDrawerExpanded),
                  items: _navMenuItems(context),
                  selectedIndex: _selectedIndex,
                  onItemTap: (item, index) => openDashboardRoute(context, item),
                  onLogout: _showLogoutDialog,
                ),

              // Main content
              Expanded(
                child: Stack(
                  children: [
                    // Background Blue Header
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: headerHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF0063a5),
                          borderRadius: isTablet
                              ? BorderRadius.zero
                              : BorderRadius.only(
                                  bottomLeft: Radius.circular(5),
                                  bottomRight: Radius.circular(5),
                                ),
                        ),
                      ),
                    ),

                    // AppBar
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: AppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        centerTitle: true,
                        iconTheme: const IconThemeData(color: Colors.white),
                        // Remove leading button for tablet view
                        leading: isTablet ? const SizedBox.shrink() : null,
                        automaticallyImplyLeading: !isTablet,
                        // Only show drawer button on mobile
                        title: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: 44,
                              maxWidth: isTablet ? 320 : 200,
                            ),
                            child: Image.asset(
                              'assets/images/prosis_pro_logo.png',
                              fit: BoxFit.contain,
                              color: Colors.white,
                              colorBlendMode: BlendMode.srcIn,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                    'assets/images/app_icon.png',
                                    height: 40,
                                    fit: BoxFit.contain,
                                    color: Colors.white,
                                    colorBlendMode: BlendMode.srcIn,
                                  ),
                            ),
                          ),
                        ),
                        actions: [
                          Builder(
                            builder: (context) => IconButton(
                              icon: FaIcon(
                                FontAwesomeIcons.language,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () => _showLanguageMenu(context),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Main content area
                    Positioned.fill(
                      top: headerHeight - 30,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 80.0,
                          left: isTablet ? 20 : 7.5,
                          right: isTablet ? 20 : 7.5,
                        ),
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: _buildMainContent(isTablet),
                        ),
                      ),
                    ),

                    // Info card
                    Positioned(
                      top: headerHeight - 40,
                      left: isTablet ? 20 : 10,
                      right: isTablet ? 20 : 10,
                      child: _buildInfoCard(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      height: 70,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(3, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 0),
        child: Row(
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Icon(
                Icons.manage_search_rounded,
                color: Color(0xFF0063a5),
                size: 30,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.dashEngineSearchCardTitle,
                    style: const TextStyle(
                      color: Color(0xFF0063a5),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.dashEngineSearchCardSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        if (_filtersError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(5),
              child: ListTile(
                dense: true,
                leading: FaIcon(
                  FontAwesomeIcons.triangleExclamation,
                  color: Colors.red.shade800,
                ),
                title: Text(
                  _filtersError!,
                  style: TextStyle(fontSize: 12, color: Colors.red.shade900),
                ),
                trailing: TextButton(
                  onPressed: _loadDashboardFilters,
                  child: Text(context.l10n.dashRetry),
                ),
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildDropdownRow(
                      header: appText(context, 'Make'),
                      hint: appText(context, 'Select Make'),
                      value: selectedMake,
                      items: _makeOptions,
                      onChanged: (value) {
                        setState(() {
                          selectedMake = value;
                          selectedModel = null;
                          selectedYear = null;
                          selectedVIN = null;
                          selectedLiter = null;
                          selectedEngineCode = null;
                          selectedCyl = null;
                          selectedFuel = null;
                          selectedCID = null;
                          _modelOptions = const ['—'];
                          _yearOptions = const ['—'];
                          _vinOptions = const ['—'];
                          _literOptions = const ['—'];
                          _engineCodeOptions = const ['—'];
                          _cylOptions = const ['—'];
                          _fuelOptions = const ['—'];
                          _cidOptions = const ['—'];
                          _castingCriteriaOptions = const [];
                          _castingTypeOptions = const [];
                          selectedCastingCriteria = null;
                          selectedCastingType = null;
                        });
                        _loadModelOptions();
                        _loadYearOptions();
                        _loadVinOptions();
                        _loadLiterOptions();
                        _loadEngineCodeOptions();
                        _loadCylOptions();
                        _loadFuelOptions();
                        _loadCidOptions();
                        _loadSectionOptions();
                        _loadCastingCriteriaOptions();
                        _loadCastingTypeOptions();
                      },
                      onTap: _loadMakeOptions,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownRow(
                      header: appText(context, 'Model'),
                      hint: appText(context, 'Select Model'),
                      value: selectedModel,
                      items: _modelOptions,
                      onChanged: (value) =>
                          setState(() => selectedModel = value),
                      onTap: _loadModelOptions,
                      enabled: selectedMake != null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDropdownRow(
                      header: appText(context, 'Year'),
                      hint: appText(context, 'Select Year'),
                      value: selectedYear,
                      items: _yearOptions,
                      onChanged: (value) =>
                          setState(() => selectedYear = value),
                      onTap: _loadYearOptions,
                      enabled: selectedMake != null,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownRow(
                      header: appText(context, 'VIN'),
                      hint: appText(context, 'Select VIN'),
                      value: selectedVIN,
                      items: _vinOptions,
                      onChanged: (value) => setState(() => selectedVIN = value),
                      onTap: _loadVinOptions,
                      enabled: selectedMake != null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDropdownRow(
                      header: appText(context, 'Liter'),
                      hint: appText(context, 'Select Liter'),
                      value: selectedLiter,
                      items: _literOptions,
                      onChanged: (value) =>
                          setState(() => selectedLiter = value),
                      onTap: _loadLiterOptions,
                      enabled: selectedMake != null,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownRow(
                      header: appText(context, 'CID'),
                      hint: appText(context, 'Select CID'),
                      value: selectedCID,
                      items: _cidOptions,
                      onChanged: (value) => setState(() => selectedCID = value),
                      onTap: _loadCidOptions,
                      enabled: selectedMake != null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildDropdownRow(
                      header: appText(context, 'Engine Code'),
                      hint: appText(context, 'Select Code'),
                      value: selectedEngineCode,
                      items: _engineCodeOptions,
                      onChanged: (value) =>
                          setState(() => selectedEngineCode = value),
                      onTap: _loadEngineCodeOptions,
                      enabled: selectedMake != null,
                    ),
                    const SizedBox(width: 8),
                    _buildDropdownRow(
                      header: appText(context, 'Cyl'),
                      hint: 'Select Cyl',
                      value: selectedCyl,
                      items: _cylOptions,
                      onChanged: (value) => setState(() => selectedCyl = value),
                      onTap: _loadCylOptions,
                      enabled: selectedMake != null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDropdownRow(
                      header: appText(context, 'Fuel'),
                      hint: appText(context, 'Select fuel'),
                      value: selectedFuel,
                      items: _fuelOptions,
                      onChanged: (value) =>
                          setState(() => selectedFuel = value),
                      onTap: _loadFuelOptions,
                      enabled: selectedMake != null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _isChecked,
                        onChanged: (bool? value) {
                          setState(() {
                            _isChecked = value ?? false;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(appText(context, 'Custom Engine')),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppOutlinedButton(
                label: context.l10n.actionClear,
                icon: const FaIcon(
                  FontAwesomeIcons.xmark,
                  color: Colors.red,
                  size: 18,
                ),
                height: 50,
                onPressed: () {
                  setState(() {
                    selectedMake = null;
                    selectedModel = null;
                    selectedYear = null;
                    selectedVIN = null;
                    selectedLiter = null;
                    selectedCID = null;
                    selectedEngineCode = null;
                    selectedCyl = null;
                    selectedFuel = null;
                    selectedSection = null;
                    selectedDescription = null;
                    selectedCastingCriteria = null;
                    selectedCastingType = null;
                    _modelOptions = const ['—'];
                    _yearOptions = const ['—'];
                    _vinOptions = const ['—'];
                    _literOptions = const ['—'];
                    _cidOptions = const ['—'];
                    _engineCodeOptions = const ['—'];
                    _cylOptions = const ['—'];
                    _fuelOptions = const ['—'];
                    _sectionOptions = const ['—'];
                    _descriptionOptions = const ['—'];
                    _castingCriteriaOptions = const [];
                    _castingTypeOptions = const [];
                  });
                  _measurementController.clear();
                  _castingNumberController.clear();
                },
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppFilledButton(
                label: context.l10n.actionSearch,
                icon: const FaIcon(
                  FontAwesomeIcons.search,
                  color: Colors.white,
                  size: 18,
                ),
                height: 50,
                onPressed: () {
                  if (selectedMake == null || selectedMake!.trim().isEmpty) {
                    context.showAppSnackBar(
                      appText(context, 'Please select a make first.'),
                      variant: AppSnackBarVariant.error,
                    );
                    return;
                  }
                  Navigator.pushNamed(
                    context,
                    AppRoutes.enginespec,
                    arguments: EngineSpecSearchArgs(
                      basicSearch: {
                        'vehicleType': 'ALL',
                        'make': selectedMake ?? '',
                        'model': selectedModel ?? '',
                        'year': selectedYear ?? '',
                        'vin': selectedVIN ?? '',
                        'liter': selectedLiter ?? '',
                        'cid': selectedCID ?? '',
                        'engineCode': selectedEngineCode ?? '',
                        'cylinder': selectedCyl ?? '',
                        'fuelType': selectedFuel ?? '',
                      },
                    ),
                  );
                  debugPrint(
                    'Engine search args: ${{'vehicleType': 'ALL', 'make': selectedMake ?? '', 'model': selectedModel ?? '', 'year': selectedYear ?? '', 'vin': selectedVIN ?? '', 'liter': selectedLiter ?? '', 'cid': selectedCID ?? '', 'engineCode': selectedEngineCode ?? '', 'cylinder': selectedCyl ?? '', 'fuelType': selectedFuel ?? ''}}',
                  );
                },
                elevation: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                appText(context, 'ADVANCED OPTIONS'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[500],
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isAdvancedSearchVisible = !_isAdvancedSearchVisible;
                if (_isAdvancedSearchVisible) {
                  _isCastingSearchVisible = false;
                  _scrollToSection(_advancedSearchKey);
                }
              });
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: _isAdvancedSearchVisible
                  ? Colors.white
                  : AppTheme.primaryButton,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: BorderSide(
                color: _isAdvancedSearchVisible
                    ? Colors.black
                    : AppTheme.primaryButton,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            icon: FaIcon(
              _isAdvancedSearchVisible
                  ? FontAwesomeIcons.angleUp
                  : FontAwesomeIcons.sliders,
              size: 22,
              color: _isAdvancedSearchVisible ? Colors.black : Colors.white,
            ),
            label: Text(
              _isAdvancedSearchVisible
                  ? appText(context, 'Hide component search')
                  : appText(context, 'Search By Component & Size'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isAdvancedSearchVisible ? Colors.black : Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isCastingSearchVisible = !_isCastingSearchVisible;
                if (_isCastingSearchVisible) {
                  _isAdvancedSearchVisible = false;
                  _scrollToSection(_castingSearchKey);
                }
              });
              if (_isCastingSearchVisible) {
                _loadCastingCriteriaOptions();
                _loadCastingTypeOptions();
              }
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: _isCastingSearchVisible
                  ? Colors.white
                  : AppTheme.primaryButton,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              side: BorderSide(
                color: _isCastingSearchVisible
                    ? Colors.black
                    : AppTheme.primaryButton,
                width: 1,
              ),
            ),
            icon: FaIcon(
              _isCastingSearchVisible
                  ? FontAwesomeIcons.angleUp
                  : FontAwesomeIcons.shapes,
              size: 22,
              color: _isCastingSearchVisible ? Colors.black : Colors.white,
            ),

            label: Text(
              _isCastingSearchVisible
                  ? appText(context, 'Hide Casting Search')
                  : appText(context, 'Casting Search'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isCastingSearchVisible ? Colors.black : Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_isAdvancedSearchVisible)
          Column(
            key: _advancedSearchKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      appText(context, 'SEARCH BY COMPONENT & SIZE'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildDropdownRow(
                            header: appText(context, 'Make (Required) *'),
                            hint: appText(context, 'Select Make'),
                            value: selectedAdvancedMake,
                            items: _makeOptions,
                            onChanged: (value) {
                              setState(() {
                                selectedAdvancedMake = value;
                                selectedSection = null;
                                selectedDescription = null;
                                _sectionOptions = const ['—'];
                                _descriptionOptions = const ['—'];
                              });
                            },
                            onTap: _loadMakeOptions,
                          ),
                          const SizedBox(width: 8),
                          _buildDropdownRow(
                            header: appText(context, 'Section'),
                            hint: appText(context, 'Select Select'),
                            value: selectedSection,
                            items: _sectionOptions,
                            onChanged: (value) {
                              setState(() {
                                selectedSection = value;
                                selectedDescription = null;
                                _descriptionOptions = const ['—'];
                              });
                              _loadDescriptionOptions();
                            },
                            onTap: _loadSectionOptions,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _buildDropdownRow(
                            header: appText(context, 'Description'),
                            hint: appText(context, 'Select Description'),
                            value: selectedDescription,
                            items: _descriptionOptions,
                            onChanged: (value) =>
                                setState(() => selectedDescription = value),
                            onTap: _loadDescriptionOptions,
                            enabled: selectedSection != null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appText(context, 'Measurement'),
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                SizedBox(
                                  height: 48,
                                  child: TextField(
                                    controller: _measurementController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d*\.?\d{0,4}'),
                                      ),
                                    ],
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 0,
                                          ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(4),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(4),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(4),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF0063a5),
                                          width: 1,
                                        ),
                                      ),
                                      hintText: appText(
                                        context,
                                        'Type in the measurement',
                                      ),
                                      hintStyle: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            appText(context, 'Unit:'),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                          ),
                          _buildRadioOption('inc'),
                          _buildRadioOption('mm'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (selectedAdvancedMake == null ||
                                selectedAdvancedMake!.trim().isEmpty) {
                              context.showAppSnackBar(
                                appText(context, 'Please select a make first.'),
                                variant: AppSnackBarVariant.error,
                              );
                              return;
                            }
                            if (selectedSection == null ||
                                selectedSection!.trim().isEmpty) {
                              context.showAppSnackBar(
                                appText(context, 'Please select a section.'),
                                variant: AppSnackBarVariant.error,
                              );
                              return;
                            }
                            if (selectedDescription == null ||
                                selectedDescription!.trim().isEmpty) {
                              context.showAppSnackBar(
                                appText(
                                  context,
                                  'Please select a description.',
                                ),
                                variant: AppSnackBarVariant.error,
                              );
                              return;
                            }
                            final measurement = _measurementController.text
                                .trim();
                            Navigator.pushNamed(
                              context,
                              AppRoutes.enginespec,
                              arguments: EngineSpecSearchArgs(
                                mode: 'advanced',
                                criteria: [
                                  {
                                    'makeName': selectedAdvancedMake ?? '',
                                    'tableName': selectedSection ?? '',
                                    'columnName': selectedDescription ?? '',
                                    'givenSearchRange': 0,
                                    'advanceSearchRange': 0,
                                    'measurement': measurement,
                                  },
                                ],
                                basicSearch: {
                                  'vehicleType': 'ALL',
                                  'make': selectedAdvancedMake ?? '',
                                  'model': '',
                                  'year': '',
                                  'vin': '',
                                  'liter': '',
                                  'cid': '',
                                  'engineCode': '',
                                  'cylinder': '',
                                  'fuelType': '',
                                },
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryButton,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          icon: const FaIcon(FontAwesomeIcons.search, size: 20),
                          label: Text(
                            appText(context, 'Search'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        if (_isCastingSearchVisible) ...[
          const SizedBox(height: 10),
          Column(
            key: _castingSearchKey,
            children: [
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      appText(context, 'CASTING SEARCH'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildTextFieldRow(
                            header: appText(context, 'Casting Number'),
                            hint: appText(context, 'Enter casting number'),
                            controller: _castingNumberController,
                            onChanged: (value) {
                              setState(() {});
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildDropdownRow(
                            header: appText(context, 'Search Criteria'),
                            hint: appText(context, 'Select Search'),
                            value: selectedCastingCriteria,
                            items: _castingCriteriaOptions
                                .map((item) => item.value ?? '')
                                .where((value) => value.isNotEmpty)
                                .toList(),
                            displayLabels: {
                              for (final item in _castingCriteriaOptions)
                                if ((item.value ?? '').isNotEmpty)
                                  item.value!: item.label ?? item.value!,
                            },
                            onChanged: (value) => setState(() {
                              selectedCastingCriteria = _castingCriteriaOptions
                                  .firstWhere(
                                    (item) =>
                                        item.label == value ||
                                        item.value == value,
                                    orElse: () =>
                                        CastingCriteriaItem(value: value),
                                  )
                                  .value;
                            }),
                            onTap: _loadCastingCriteriaOptions,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _buildDropdownRow(
                            header: appText(context, 'Casting Type'),
                            hint: appText(context, 'Select Casting Type'),
                            value: selectedCastingType,
                            items: _castingTypeOptions
                                .map((item) => item.value ?? '')
                                .where((value) => value.isNotEmpty)
                                .toList(),
                            displayLabels: {
                              for (final item in _castingTypeOptions)
                                if ((item.value ?? '').isNotEmpty)
                                  item.value!: item.label ?? item.value!,
                            },
                            onChanged: (value) => setState(() {
                              selectedCastingType = _castingTypeOptions
                                  .firstWhere(
                                    (item) =>
                                        item.label == value ||
                                        item.value == value,
                                    orElse: () => CastingTypeItem(value: value),
                                  )
                                  .value;
                            }),
                            onTap: _loadCastingTypeOptions,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final castingNumber = _castingNumberController.text
                                .trim();
                            if (castingNumber.isEmpty) {
                              context.showAppSnackBar(
                                appText(
                                  context,
                                  'Please enter a casting number.',
                                ),
                                variant: AppSnackBarVariant.error,
                              );
                              return;
                            }
                            Navigator.pushNamed(
                              context,
                              AppRoutes.enginespec,
                              arguments: EngineSpecSearchArgs(
                                mode: 'casting',
                                castingNumber: castingNumber,
                                castingCriteria: selectedCastingCriteria ?? '',
                                castingType: selectedCastingType ?? '',
                                basicSearch: const {'vehicleType': 'ALL'},
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryButton,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          icon: const FaIcon(FontAwesomeIcons.search, size: 20),
                          label: Text(
                            appText(context, 'Search'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }

  Future<bool> _showExitPopup() async {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).dialogBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
        ),
        padding: EdgeInsets.fromLTRB(
          28,
          16,
          28,
          28 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 14),
              Text(
                context.l10n.dashExitAppMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 28),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(
                            color: colorScheme.onSurface.withOpacity(0.2),
                          ),
                        ),
                      ),
                      child: Text(
                        context.l10n.dashExitCancel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        context.l10n.dashExitConfirm,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return result ?? false;
  }

  void _showLogoutDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      isScrollControlled: true,
      builder: (sheetContext) =>
          _LogoutDialogContent(dialogContext: sheetContext),
    );
  }

  Widget _buildRadioOption(String value) {
    final bool isSelected = _selectedUnit == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedUnit = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppTheme.primaryButton : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryButton
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: const FaIcon(
                        FontAwesomeIcons.check,
                        size: 12,
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              appText(context, value),
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppTheme.primaryButton : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownRow({
    required String hint,
    required String header,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    VoidCallback? onTap,
    bool enabled = true,
    Map<String, String>? displayLabels,
  }) {
    return Expanded(
      child: CustomDropdown(
        hintText: hint,
        value: value,
        items: items,
        onChanged: onChanged,
        headerText: header,
        onTap: onTap,
        enabled: enabled,
        displayLabels: displayLabels,
      ),
    );
  }

  Widget _buildTextFieldRow({
    required String header,
    required String hint,
    ValueChanged<String>? onChanged,
    TextEditingController? controller,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            header,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 48,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              maxLines: 1,
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: const BorderSide(
                    color: Color(0xFF0063a5),
                    width: 1,
                  ),
                ),
                hintText: hint,
                hintStyle: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutDialogContent extends StatelessWidget {
  final BuildContext dialogContext;

  const _LogoutDialogContent({required this.dialogContext});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        28,
        16,
        28,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).dialogBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ─────────────────────────────────────────
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          // Image.asset("assets/images/logout.png"),
          // Text(
          //   dialogContext.l10n.dialogTitleLogoutLb,
          //   style: const TextStyle(
          //     fontSize: 20,
          //     fontWeight: FontWeight.w700,
          //     letterSpacing: -0.3,
          //   ),
          //   textAlign: TextAlign.center,
          // ),
          // const SizedBox(height: 8),

          // ── Message ─────────────────────────────────────────────
          Text(
            dialogContext.l10n.dialogMsgLogoutLb,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),

          // ── Actions ─────────────────────────────────────────────
          Row(
            children: [
              // Cancel
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    dialogContext.l10n.dialogCancel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Logout
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    await AppServices.authRepository.logout();
                    if (!context.mounted) return;
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryButton,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: Text(
                    dialogContext.l10n.drawerLogoutLb,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Safe area bottom gap ────────────────────────────────
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class CustomDropdown extends StatelessWidget {
  final String hintText;
  final String headerText;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final VoidCallback? onTap;
  final bool enabled;
  final Map<String, String>? displayLabels;

  const CustomDropdown({
    super.key,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.headerText,
    this.onTap,
    this.enabled = true,
    this.displayLabels,
  });

  String _labelFor(String item) => displayLabels?[item] ?? item;

  @override
  Widget build(BuildContext context) {
    final uniqueItems = items.toSet().toList();
    final safeValue = uniqueItems.contains(value) ? value : null;
    final fillColor = enabled ? Colors.white : Colors.grey.shade100;
    final hintColor = enabled ? Colors.grey[500] : Colors.grey[400];
    final textColor = enabled ? Colors.black87 : Colors.grey.shade500;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          headerText,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        DropdownSearch<String>(
          items: uniqueItems,
          selectedItem: safeValue,
          enabled: enabled,
          itemAsString: _labelFor,
          dropdownBuilder: (context, selectedItem) {
            if (selectedItem == null || selectedItem.isEmpty) {
              return Text(
                hintText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: hintColor, fontSize: 14),
              );
            }
            return Text(
              _labelFor(selectedItem),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            );
          },
          filterFn: (item, filter) {
            final q = filter.trim().toLowerCase();
            if (q.isEmpty) return true;
            final label = _labelFor(item).toLowerCase();
            return label.contains(q) || item.toLowerCase().contains(q);
          },
          onChanged: enabled
              ? (selected) {
                  if (selected == safeValue) {
                    onChanged(null);
                  } else {
                    onChanged(selected);
                  }
                }
              : null,
          onBeforePopupOpening: onTap == null || !enabled
              ? null
              : (_) async {
                  onTap!();
                  return true;
                },
          clearButtonProps: const ClearButtonProps(isVisible: false),
          dropdownButtonProps: DropdownButtonProps(
            icon: FaIcon(
              FontAwesomeIcons.angleDown,
              color: enabled ? Colors.grey : Colors.grey[400],
              size: 13,
            ),
          ),
          dropdownDecoratorProps: DropDownDecoratorProps(
            dropdownSearchDecoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(
                  color: Color(0xFF0063a5),
                  width: 1,
                ),
              ),
              disabledBorder: border,
              filled: true,
              fillColor: fillColor,
              hintText: hintText,
              hintStyle: TextStyle(
                color: hintColor,
                fontSize: 14,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            baseStyle: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchDelay: Duration.zero,
            constraints: const BoxConstraints(maxHeight: 320),
            menuProps: MenuProps(backgroundColor: Colors.white, elevation: 8),
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                hintText: appText(context, 'Search…'),
                isDense: true,
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: Color(0xFF0063a5)),
                ),
              ),
            ),
            itemBuilder: (context, item, isSelected) {
              final label = _labelFor(item);
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF0063a5)
                              : Colors.black87,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const FaIcon(
                        FontAwesomeIcons.check,
                        color: Color(0xFF0063a5),
                        size: 20,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
