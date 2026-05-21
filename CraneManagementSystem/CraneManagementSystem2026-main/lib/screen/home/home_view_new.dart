import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/tab_item.dart';
import 'package:fleet_management/component/theme_controller.dart';
import 'package:fleet_management/screen/auth/login/login_view_new.dart';
import 'package:fleet_management/screen/change_password/change_password_view.dart';
import 'package:fleet_management/screen/advance_request/advance_request_view.dart';
import 'package:fleet_management/screen/expense_entry/expense_entry_view.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/notification/notification_view.dart';
import 'package:fleet_management/screen/profile/profile_view_new.dart';
import 'package:fleet_management/screen/vehicle_activity/vehicle_activity_list_view.dart';
import 'package:fleet_management/screen/vehicle_ticket/vehicle_ticket_list_view.dart';
import 'package:fleet_management/services/notification_services.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/network.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_dashboard_card_list.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_logout_dialog.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_pie_chart_title.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../utils/url.dart';
import '../../widget/custom_progress_indicator.dart';
import '../consumption/consumption_list_view.dart';
import '../mobilization/mobilization_list_view.dart';
import '../vehicle_details/vehicle_details_view.dart';
import '../vehicle_query/vehicle_query_view.dart';
import 'package:badges/badges.dart' as badges;

class HomeViewNewScreen extends StatefulWidget {
  const HomeViewNewScreen({super.key});

  @override
  State<HomeViewNewScreen> createState() => _HomeViewNewScreenState();
}

class _HomeViewNewScreenState extends State<HomeViewNewScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final HomeController _controller = Get.put(HomeController());
  final NotificationServices _notificationServices = NotificationServices();

  AppUpdateInfo? _updateInfo;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  int _selectedTabIndex = 0;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isConnected = true;
  bool _hasLoadedDashboard = false;
  bool _isTapDisabled = false;
  String location = 'Fetching location...';
  Timer? _connectivityTimer;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Validate login state

    if (PreferenceUtils.getLoginFinancialYear().isEmpty) {
      Get.offAll(() => const LoginViewNewScreen());
      return;
    }

    // Initialize app info
    _appInfo();

    // Set login state
    PreferenceUtils.setIsLogin(true);
    _controller.drawerSelectedIndex = 0;

    // Check initial connectivity
    await _checkConnectivity();

    // Setup connectivity listener
    _setupConnectivityListener();

    // Load initial data
    await _loadData();

    // Setup notifications
    _setupNotifications();

    // Get location
    _getCurrentLocation();

    // Check for updates
    if (Platform.isAndroid) {
      checkForUpdate();
    }

    // Setup page controller listener
    _pageController.addListener(_onPageChanged);
  }

  void _setupConnectivityListener() {
    try {
      _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
        (ConnectivityResult result) {
          // Single result, not List
          if (mounted) {
            final isConnected = result != ConnectivityResult.none;

            if (_isConnected != isConnected) {
              setState(() {
                _isConnected = isConnected;
              });

              if (isConnected) {
                _loadData();
              } else {
                CustomSnackBarHelper.showGetXCustomSnackBar(
                  message: 'Internet connection lost',
                );
              }
            }
          }
        },
      );
    } catch (e) {
      print(e);
    }
  }

  void _setupNotifications() {
    _notificationServices.requestNotificationPermission();
    _notificationServices.firebaseInit(context);
    _notificationServices.setUpInterMsg(context);
    _notificationServices.getDeviceToken().then(
          (value) => debugPrint('Device Token: $value'),
        );
  }

  void _onPageChanged() {
    if (_pageController.hasClients) {
      final page = _pageController.page?.round() ?? 0;
      if (_currentPage != page) {
        setState(() {
          _currentPage = page;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    _connectivityTimer?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.drawerSelectedIndex = 0;
      _checkConnectivity();
    }
  }

  Future<bool> _onWillPop() {
    final now = DateTime.now();
    if (_controller.currentBackPressTime == null ||
        now.difference(_controller.currentBackPressTime!) >
            const Duration(seconds: 2)) {
      _controller.currentBackPressTime = now;
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Press back again to exit app.',
      );
      return Future.value(false);
    }
    return Future.value(true);
  }

  Future<void> _checkConnectivity() async {
    try {
      final hasInternet = await Network.isConnected();
      if (mounted) {
        setState(() {
          _isConnected = hasInternet;
        });
      }
    } catch (e) {
      debugPrint('Connectivity check error: $e');
    }
  }

  Future<void> _loadData() async {
    if (!await Network.isConnected()) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: Constants.networkMsg,
      );
      return;
    }

    if (_controller.isDashContentLoading) return;

    setState(() {
      _controller.isDashContentLoading = true;
    });

    try {
      await Future.wait([
        _controller.getTodayAttendance(PreferenceUtils.getEmployeeID()),
        _controller.fetchUserProfile(),
        _controller.fetchMenuData(),
        _controller.fetchSiteNameAPICall(),
        _controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
        _controller.fetchMachineData(""),
        _controller.fetchNotificationData(),
      ]);
    } catch (error) {
      CustomSnackBarHelper.showGetXCustomSnackBar(
        message: 'Failed to load data: ${error.toString()}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _controller.isDashContentLoading = false;
          _hasLoadedDashboard = true;
        });
      }
    }
  }

  void _appInfo() {
    PackageInfo.fromPlatform().then((PackageInfo packageInfo) {
      _controller.version = packageInfo.version;
      _controller.buildNumber = packageInfo.buildNumber;
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          location = 'Location services are disabled.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            location = 'Location permissions are denied.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          location = 'Location permissions are permanently denied.';
        });
        return;
      }

      final currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      if (mounted) {
        setState(() {
          _controller.position = currentPosition;
          location = 'Lat: ${currentPosition.latitude.toStringAsFixed(4)}, '
              'Lng: ${currentPosition.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (e) {
      debugPrint("Location error: $e");
      if (mounted) {
        setState(() {
          location = 'Unable to fetch location';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(),
      body: WillPopScope(
        onWillPop: _onWillPop,
        child: _buildBody(),
      ),
      drawer: _buildDrawer(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return CustomAppBar(
      title: 'Dashboard',
      actions: [
        // Multiple sites button
        IconButton(
          onPressed: () => _showMultipleAccountBottomDialog(context),
          icon: const Icon(Icons.business),
          tooltip: 'Switch Site',
        ),
        // Notification button with badge
        ValueListenableBuilder<int>(
          valueListenable: _controller.notificationCount,
          builder: (context, count, child) {
            return badges.Badge(
              position: badges.BadgePosition.topEnd(top: 2, end: 6),
              showBadge: count > 0,
              badgeContent: Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => Get.to(() => const NotificationViewScreen()),
                tooltip: 'Notifications',
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (!_isConnected) {
      return CustomMsgShow(
        imagePath: 'assets/images/ic_no_internet.png',
        buttonText: 'Retry',
        msgText: Constants.networkTitleMsg,
        additionalText: Constants.networkMsg,
        onPressed: _loadData,
      );
    }

    if (_controller.isDashContentLoading || !_hasLoadedDashboard) {
      final shimmer = _buildDashboardShimmer();
      if (_hasLoadedDashboard) {
        return RefreshIndicator(
          onRefresh: _loadData,
          color: ColorConfig.lightPrimaryColor,
          child: shimmer,
        );
      }
      return shimmer;
    }

    if (_controller.dashAccess != 'true') {
      return _buildHomeAccess();
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: ColorConfig.lightPrimaryColor,
      child: _mainContent(),
    );
  }

  Widget _buildShimmerBox({
    double? height,
    double? width,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(12)),
  }) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius,
      ),
    );
  }

  Widget _buildDashboardShimmer() {
    final showCheckIn = PreferenceUtils.getEmployeeID().isNotEmpty &&
        PreferenceUtils.getEmployeeID() != '0';

    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showCheckIn)
                _buildShimmerBox(
                    height: 200, borderRadius: BorderRadius.circular(16)),
              if (showCheckIn) const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildShimmerBox(height: 120)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildShimmerBox(height: 120)),
                ],
              ),
              const SizedBox(height: 24),
              _buildShimmerBox(
                  height: 48, borderRadius: BorderRadius.circular(24)),
              const SizedBox(height: 20),
              _buildShimmerBox(
                  height: 220, borderRadius: BorderRadius.circular(16)),
              const SizedBox(height: 20),
              _buildShimmerBox(height: 92),
              const SizedBox(height: 24),
              _buildShimmerBox(height: 22, width: 180),
              const SizedBox(height: 12),
              _buildShimmerBox(
                  height: 150, borderRadius: BorderRadius.circular(16)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mainContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (PreferenceUtils.getEmployeeID().isNotEmpty &&
                PreferenceUtils.getEmployeeID() != "0")
              _buildCheckInOutSection(),

            const SizedBox(height: 20),

            _buildVehicleStatusSection(),

            const SizedBox(height: 24),

            _buildTabBar(),

            const SizedBox(height: 20),

            // Tab content
            _buildTabContent(),

            const SizedBox(height: 24),

            // Vehicle activity section
            _buildVehicleActivitySection(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInOutSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Timer display
            StreamBuilder(
              stream: Stream.periodic(const Duration(seconds: 1)),
              builder: (context, snapshot) {
                final checkInTime = _controller.checkInTime.value;

                if (checkInTime.isEmpty) {
                  return const Text(
                    "00:00:00",
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }

                try {
                  final punchInDateTime =
                      DateFormat('dd/MM/yyyy HH:mm').parse(checkInTime);
                  final diff = DateTime.now().difference(punchInDateTime);

                  final hours = diff.inHours.toString().padLeft(2, '0');
                  final minutes =
                      (diff.inMinutes % 60).toString().padLeft(2, '0');
                  final seconds =
                      (diff.inSeconds % 60).toString().padLeft(2, '0');

                  return Column(
                    children: [
                      Text(
                        "$hours:$minutes:$seconds",
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Working Hours',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  );
                } catch (e) {
                  return Text(
                    'Invalid time',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red[400],
                    ),
                  );
                }
              },
            ),

            const SizedBox(height: 24),

            // Check in/out button
            Obx(() {
              if (_controller.isCheckInVisible.value) {
                return const SizedBox.shrink();
              }

              return GestureDetector(
                onTap: _isTapDisabled ? null : _handleCheckInOut,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 140,
                  width: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isTapDisabled
                          ? [Colors.grey[300]!, Colors.grey[400]!]
                          : [
                              ColorConfig.lightPrimaryColor,
                              ColorConfig.lightPrimaryColor.withOpacity(0.8),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isTapDisabled
                            ? Colors.grey.withOpacity(0.3)
                            : ColorConfig.lightPrimaryColor.withOpacity(0.4),
                        spreadRadius: 2,
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fingerprint_outlined,
                        size: 50,
                        color: _isTapDisabled ? Colors.grey[600] : Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Obx(() => Text(
                            _controller.isCheckOutVisible.value
                                ? 'Check Out'
                                : 'Check In',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isTapDisabled
                                  ? Colors.grey[600]
                                  : Colors.white,
                            ),
                          )),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            // Check-in time display
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ColorConfig.lightPrimaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.login,
                        size: 20,
                        color: ColorConfig.lightPrimaryColor,
                      ),
                      const SizedBox(width: 8),
                      Obx(() => Text(
                            _controller.checkInTime.isEmpty
                                ? '--:--'
                                : _controller.checkInTime.value,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleCheckInOut() {
    setState(() {
      _isTapDisabled = true;
    });

    if (_controller.vehicleNoListFinal.length <= 1 ||
        _controller.attendanceID.value != '0') {
      _controller.checkIn();
    } else {
      _showCraneBottomDialog();
    }

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isTapDisabled = false;
        });
      }
    });
  }

  Widget _buildVehicleStatusSection() {
    int active = 0;
    int inActive = 0;

    for (var vehicle in _controller.numberOfVehicleList) {
      final status = vehicle['Crane_StatusDesc'].toString().toLowerCase();
      final count = int.tryParse(vehicle['CNTCraneStatus'].toString()) ?? 0;

      if (status == 'idle') {
        inActive = count;
      } else if (status == 'active') {
        active = count;
      }
    }

    return Row(
      children: [
        Expanded(
          child: ContainerWithCircularProgressBar(
            name: 'Active',
            percentage: active,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ContainerWithCircularProgressBar(
            name: 'Idle',
            percentage: inActive,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DefaultTabController(
        length: 3,
        child: TabBar(
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: ColorConfig.lightPrimaryColor,
            borderRadius: BorderRadius.circular(24),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black54,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          onTap: (index) {
            setState(() {
              _selectedTabIndex = index;
              _currentPage = 0;
            });
          },
          tabs: [
            TabItem(
              imagePath: 'assets/icon/ic_vehicle.svg',
              title: PreferenceUtils.getTitleName(),
              check: _selectedTabIndex == 0,
            ),
            TabItem(
              imagePath: 'assets/icon/ic_ticket.svg',
              title: 'Ticket',
              check: _selectedTabIndex == 1,
            ),
            TabItem(
              imagePath: 'assets/icon/ic_consumption.svg',
              title: 'Consumption',
              check: _selectedTabIndex == 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey(_selectedTabIndex),
        children: [
          // Pie chart section
          if (_selectedTabIndex == 0)
            _buildVehicleChart()
          else if (_selectedTabIndex == 1)
            _buildTicketChart()
          else
            _buildConsumptionChart(),

          const SizedBox(height: 20),

          // List section
          if (_selectedTabIndex == 0)
            _buildVehicleList()
          else if (_selectedTabIndex == 1)
            _buildTicketList()
          else
            _buildConsumptionList(),
        ],
      ),
    );
  }

  Widget _buildVehicleChart() {
    if (_controller.dataMapForVehicle.isEmpty) {
      return _buildEmptyChart(_controller.statusCode);
    }

    return CustomPieChartWithTitle(
      title: 'Number of total ${PreferenceUtils.getTitleName().toLowerCase()}',
      dataMap: _controller.dataMapForVehicle,
      colorList: const [
        Color(0XFF22C444),
        Color(0XFFF7911E),
        Color(0XFF2E2E52),
        Color(0XFFE52323),
        Color(0XFF32CAF9),
      ],
      chartRadius: 134,
      chartLegendSpacing: 50,
    );
  }

  Widget _buildTicketChart() {
    if (_controller.dataMapForTicket.isEmpty) {
      return _buildEmptyChart(_controller.statusCode);
    }

    return CustomPieChartWithTitle(
      title: 'Number of total ticket',
      dataMap: _controller.dataMapForTicket,
      colorList: const [
        Color(0XFF22C444),
        Color(0XFFF7911E),
        Color(0XFFE52323),
      ],
      chartRadius: 134,
      chartLegendSpacing: 85,
    );
  }

  Widget _buildConsumptionChart() {
    if (_controller.dataMapForConsumption.isEmpty) {
      return _buildEmptyChart(_controller.statusCode);
    }

    return CustomPieChartWithTitle(
      title: 'Number of total consumption',
      dataMap: _controller.dataMapForConsumption,
      colorList: const [
        Color(0XFFF7911E),
        Color(0XFF2E2E52),
      ],
      chartRadius: 134,
      chartLegendSpacing: 50,
    );
  }

  Widget _buildEmptyChart(int statusCode) {
    return SizedBox(
      height: 194,
      child: Center(
        child: Text(
          statusCode == 204
              ? Constants.noDataMsg
              : statusCode == 200
                  ? ''
                  : Constants.somethingWrongMsg,
          style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildVehicleList() {
    return _buildHorizontalList(
      items: _controller.numberOfVehicleList,
      onTap: (index) {
        final item = _controller.numberOfVehicleList[index];
        final status = item['Crane_StatusDesc'].toString().toLowerCase();
        final count = item['CNTCraneStatus'].toString();

        if (status == 'idle' || item['Crane_StatusID'] == '2') {
          return;
        }

        if (count == '0') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: 'No data found...',
          );
        } else {
          Get.to(() => const VehicleDetailsViewScreen(), arguments: {
            'Machine_StatusDesc': item['Crane_StatusDesc'],
            'Machine_StatusID': item['Crane_StatusID'],
            'DashboardType': 'CraneStatus',
          });
        }
      },
    );
  }

  Widget _buildTicketList() {
    return _buildHorizontalList(
      items: _controller.numberOfTicketList,
      onTap: (index) {
        final item = _controller.numberOfTicketList[index];
        final count = item['CNTCraneTicket'].toString();

        if (count == '0') {
          CustomSnackBarHelper.showGetXCustomSnackBar(
            message: 'No data found...',
          );
        } else {
          Get.to(() => const VehicleDetailsViewScreen(), arguments: {
            'Machine_StatusDesc': item['Crane_StatusDesc'],
            'Machine_StatusID': item['Crane_StatusID'],
            'DashboardType': 'CraneTicket',
          });
        }
      },
    );
  }

  Widget _buildConsumptionList() {
    return _buildHorizontalList(
      items: _controller.numberOfConsumptionList,
      onTap: null,
    );
  }

  Widget _buildHorizontalList({
    required List items,
    void Function(int)? onTap,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 92,
          child: PageView.builder(
            controller: _pageController,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final count = _selectedTabIndex == 0
                  ? item['CNTCraneStatus']
                  : _selectedTabIndex == 1
                      ? item['CNTCraneTicket']
                      : item['CNTFuelConsumption'];

              final text = _selectedTabIndex == 0
                  ? _capitalizeFirstLetter(item['Crane_StatusDesc'])
                  : item['Crane_StatusDesc'];

              return Container(
                width: MediaQuery.of(context)
                    .size
                    .width, // Full screen width for snapping; adjust if needed
                child: InkWell(
                  onTap: onTap != null ? () => onTap(index) : null,
                  borderRadius: BorderRadius.circular(12),
                  child: DashboardMultipleCardList(
                    count: count,
                    text: text,
                    percentage: int.tryParse(count.toString()) ?? 0,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _buildPageIndicator(items.length),
      ],
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: index == _currentPage ? 10 : 6,
          width: index == _currentPage ? 10 : 6,
          decoration: BoxDecoration(
            color: index == _currentPage
                ? ColorConfig.lightPrimaryColor
                : Colors.grey[400],
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  String _capitalizeFirstLetter(String input) {
    if (input.isEmpty) return input;
    return input[0].toUpperCase() + input.substring(1).toLowerCase();
  }

  Widget _buildVehicleActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${PreferenceUtils.getTitleName()} Activity',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_controller.vehicleActivityList.isNotEmpty)
              TextButton(
                onPressed: () {
                  // Navigate to full activity list
                },
                child: const Text('View All'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _controller.isLoading.value && _controller.vehicleActivityList.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _controller.vehicleActivityList.isEmpty
                ? _buildEmptyActivityState()
                : _buildActivityCard(),
      ],
    );
  }

  Widget _buildEmptyActivityState() {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              _controller.statusCode == 204
                  ? Constants.noDataMsg
                  : _controller.statusCode == 0
                      ? 'Loading...'
                      : Constants.somethingWrongMsg,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard() {
    final item = _controller.vehicleActivityList[0];
    final image = item.image?.isNotEmpty == true ? item.image! : imgNoPhoto;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: NetworkImageHandler(
                  imageUrl: image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomListRow(
                    label: '${PreferenceUtils.getTitleName()} Activity No',
                    value: '${item.craneActivityPrefix}${item.craneActivityNo}',
                  ),
                  CustomListRow(
                    label: 'Site Name',
                    value: item.mstrSiteName,
                  ),
                  CustomListRow(
                    label: '${PreferenceUtils.getTitleName()} No',
                    value: item.craneRegistrationNumber,
                  ),
                  CustomListRow(
                    label: 'Activity Time',
                    value: item.activityDate,
                  ),
                  CustomListRow(
                    label: 'Remarks',
                    value: item.remarks,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor:
          PreferenceUtils.getIsTheme() ? Colors.grey[900] : Colors.white,
      child: Column(
        children: [
          _buildDrawerHeader(),
          Expanded(child: _buildDrawerMenuList()),
          _buildDrawerFooter(),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader() {
    return Container(
      height: 260,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorConfig.darkPrimaryColor,
            ColorConfig.lightPrimaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      Get.to(() => const ProfileViewNewScreen());
                    },
                    child: ValueListenableBuilder<String>(
                      valueListenable: _controller.profileImageValue,
                      builder: (context, value, child) {
                        return CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          backgroundImage:
                              value.isNotEmpty ? NetworkImage(value) : null,
                          child: value.isEmpty
                              ? Text(
                                  PreferenceUtils.getLoginFullName()
                                      .characters
                                      .first
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        );
                      },
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                      Get.to(() => const ProfileViewNewScreen());
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<String>(
                valueListenable: _controller.fullName,
                builder: (context, value, child) {
                  return Text(
                    PreferenceUtils.getLoginFullName().isNotEmpty
                        ? PreferenceUtils.getLoginFullName()
                        : 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
              Text(
                PreferenceUtils.getLoginSiteName().isNotEmpty
                    ? PreferenceUtils.getLoginSiteName().toUpperCase()
                    : '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(
                    PreferenceUtils.getLoginDesignationName().isNotEmpty
                        ? PreferenceUtils.getLoginDesignationName()
                        : '',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'FY: ${PreferenceUtils.getLoginFinancialYear()}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerMenuList() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Obx(() {
          if (_controller.isLoading.value && _controller.menuList.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (_controller.menuList.isEmpty) {
            return const SizedBox.shrink();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _controller.menuList.length,
            itemBuilder: (context, index) => _buildDrawerMenuItem(index),
          );
        }),
        _buildDrawerDivider(),
        _buildChangePasswordItem(),
        _buildLogoutItem(),
      ],
    );
  }

  Widget _buildDrawerMenuItem(int index) {
    final menuItem = _controller.menuList[index];
    final isVisible = menuItem['FlagView'].toString().toLowerCase() == 'true';

    if (!isVisible) return const SizedBox.shrink();

    final controller = menuItem['Controller'];
    final isSelected = _controller.drawerSelectedIndex == (index + 1) ||
        (index == 0 && _controller.drawerSelectedIndex == 0);

    final iconColor = isSelected
        ? Colors.white
        : (PreferenceUtils.getIsTheme() ? Colors.white : Colors.black87);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.transparent,
      ),
      child: ListTile(
        leading: _getMenuIcon(controller, iconColor),
        title: Text(
          menuItem['MenuLogoText'],
          style: TextStyle(
            color: iconColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () => _handleMenuItemTap(index, menuItem),
      ),
    );
  }

  Widget _getMenuIcon(String controller, Color color) {
    final iconMap = {
      'dashboard': 'ic_home.svg',
      'CraneTicket': 'ic_vehicle_ticket.svg',
      'CraneActivity': 'ic_vehicle_activity.svg',
      'CraneQuery': 'ic_vehicle_query.svg',
      'Consumption': 'ic_fuel_feed_in.svg',
      'Mobilization': 'ic_mobilization.svg',
      'AdvanceRequest': 'ic_advance_request.svg',
      'ExpenseEntry': 'ic_expense.svg',
    };

    final iconName = iconMap[controller] ?? 'ic_home.svg';

    return SvgPicture.asset(
      'assets/icon/$iconName',
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      height: 24,
      width: 24,
    );
  }

  void _handleMenuItemTap(int index, Map menuItem) {
    setState(() {
      _controller.drawerSelectedIndex = 0;
    });

    Navigator.pop(context);

    final args = {
      'Controller': menuItem['Controller'],
      'DropdownShow': 'true',
      'SearchShow': 'true',
      'FlagViewAccess': menuItem['FlagView'].toString().toLowerCase(),
      'FlagAddAccess': menuItem['FlagAdd'].toString().toLowerCase(),
      'FlagEditAccess': menuItem['FlagEdit'].toString().toLowerCase(),
      'FlagDeleteAccess': menuItem['FlagDelete'].toString().toLowerCase(),
      'FlagApproveAccess': menuItem['FlagApprove'].toString().toLowerCase(),
      'FlagUnApproveAccess': menuItem['FlagUnApprove'].toString().toLowerCase(),
    };

    switch (menuItem['Controller']) {
      case 'dashboard':
        Get.offAll(() => const HomeViewNewScreen(), arguments: args);
        break;
      case 'CraneTicket':
        Get.to(() => const VehicleTicketListViewScreen(), arguments: args);
        break;
      case 'CraneActivity':
        Get.to(() => const VehicleActivityListViewScreen(), arguments: args);
        break;
      case 'CraneQuery':
        Get.to(() => const VehicleQueryViewScreen(), arguments: {
          ...args,
          'VehicleID': '',
          'VehicleName': '',
        });
        break;
      case 'Consumption':
        Get.to(() => const ConsumptionListViewScreen(), arguments: args);
        break;
      case 'Mobilization':
        Get.to(() => const MobilizationListViewScreen(), arguments: args);
        break;
      case 'AdvanceRequest':
        Get.to(() => const AdvanceRequestScreenView(), arguments: args);
        break;
      case 'ExpenseEntry':
        Get.to(() => const ExpenseEntryScreenView(), arguments: args);
        break;
    }
  }

  Widget _buildDrawerDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey[300],
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildChangePasswordItem() {
    final isSelected = _controller.drawerSelectedIndex == -1;
    final iconColor = isSelected
        ? Colors.white
        : (PreferenceUtils.getIsTheme() ? Colors.white : Colors.black87);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? ColorConfig.lightPrimaryColor : Colors.transparent,
      ),
      child: ListTile(
        leading: SvgPicture.asset(
          'assets/icon/ic_change_password.svg',
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          height: 24,
          width: 24,
        ),
        title: Text(
          "Change Password",
          style: TextStyle(
            color: iconColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          setState(() {
            _controller.drawerSelectedIndex = 0;
          });
          Navigator.pop(context);
          Get.to(() => const ChangePasswordViewScreen());
        },
      ),
    );
  }

  Widget _buildLogoutItem() {
    final isSelected = _controller.drawerSelectedIndex == -2;
    final iconColor = isSelected
        ? Colors.white
        : (PreferenceUtils.getIsTheme() ? Colors.white : Colors.black87);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? Colors.red : Colors.transparent,
      ),
      child: ListTile(
        leading: SvgPicture.asset(
          'assets/icon/ic_logout.svg',
          colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          height: 24,
          width: 24,
        ),
        title: Text(
          "Logout",
          style: TextStyle(
            color: iconColor,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 15,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          setState(() {
            _controller.drawerSelectedIndex = 0;
          });
          Navigator.pop(context);
          _showLogoutDialog();
        },
      ),
    );
  }

  void _showLogoutDialog() {
    LogoutDialog.show(
      context,
      onLogoutPressed: () {
        Provider.of<ThemeController>(context, listen: false).setLightTheme();
        _controller.logoutAPICall(PreferenceUtils.getDeviceId());
      },
    );
  }

  Widget _buildDrawerFooter() {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: ColorConfig.lightPrimaryColor,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Version: ${_controller.version}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
            const Row(
              children: [
                Text(
                  'Powered by ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  'Omex Infotech',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCraneBottomDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Select Crane',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Please select the crane you started working on today.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "${PreferenceUtils.getTitleName()} No",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 16,
                  ),
                  errorText: _controller.vehicleDropdownErrorText.isNotEmpty
                      ? _controller.vehicleDropdownErrorText
                      : null,
                ),
                hint: Text(
                  'Select ${PreferenceUtils.getTitleName()} No',
                  style: const TextStyle(fontSize: 14),
                ),
                value: null,
                onChanged: (newValue) {
                  setState(() {
                    _controller.selectedCrane.value =
                        _controller.vehicleNoListFinal.firstWhere(
                      (item) => item.value == newValue,
                    );
                  });
                },
                items: _controller.vehicleNoListFinal.map((data) {
                  return DropdownMenuItem<String>(
                    value: data.value,
                    child: Text(
                      data.text ?? '',
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      buttonText: 'Cancel',
                      onPressed: () => Navigator.pop(context),
                      isLoading: false,
                      isDisable: false,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      buttonText: 'Submit',
                      onPressed: () {
                        if (_controller.selectedCrane.value != null) {
                          _controller.checkIn();
                          Navigator.pop(context);
                        }
                      },
                      isLoading: false,
                      isDisable: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showMultipleAccountBottomDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        final prefSiteName = PreferenceUtils.getLoginSiteName().toLowerCase();

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Switch Site',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select a site to switch',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _controller.siteNameListFinal.length,
                  itemBuilder: (context, index) {
                    final site = _controller.siteNameListFinal[index];
                    final siteText = site['Text'].toString();
                    final isSelected = siteText.toLowerCase() == prefSiteName;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? ColorConfig.lightPrimaryColor
                            : Colors.grey[300],
                        child: Icon(
                          Icons.business,
                          color: isSelected ? Colors.white : Colors.grey[600],
                          size: 20,
                        ),
                      ),
                      title: Text(
                        siteText,
                        style: TextStyle(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                            )
                          : null,
                      onTap: () {
                        if (isSelected) {
                          Navigator.pop(context);
                          return;
                        }

                        PreferenceUtils.setQueryMachineID('');
                        PreferenceUtils.setLoginSiteName(
                            siteText.toLowerCase());
                        PreferenceUtils.setLoginSiteId(site['value']);

                        Navigator.pop(context);
                        if (Get.isRegistered<HomeController>()) {
                          Get.find<HomeController>()
                              .resetDashboardForSiteSwitch();
                          Get.delete<HomeController>(force: true);
                        }
                        Get.offAll(() => const HomeViewNewScreen());
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> checkForUpdate() async {
    InAppUpdate.checkForUpdate().then((info) {
      setState(() {
        _updateInfo = info;
      });

      _updateInfo?.updateAvailability == UpdateAvailability.updateAvailable
          ? () {
              InAppUpdate.performImmediateUpdate().catchError((e) {
                SnackBar(
                  content: Text(e.toString()),
                  behavior: SnackBarBehavior.floating,
                );
                return AppUpdateResult.inAppUpdateFailed;
              });
            }
          : null;
    }).catchError((e) {
      SnackBar(
        content: Text(e.toString()),
        behavior: SnackBarBehavior.floating,
      );
    });
  }

  void _showSnack(String text) {
    if (_scaffoldKey.currentContext != null) {
      ScaffoldMessenger.of(_scaffoldKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildHomeAccess() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Colors.grey[400],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Access Restricted',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Your home screen access is not allowed. Please contact your system administrator for assistance.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  _showLogoutDialog();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
