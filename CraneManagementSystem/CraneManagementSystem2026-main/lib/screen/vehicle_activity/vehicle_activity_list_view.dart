import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/model/crane_activity_list_model.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/vehicle_activity/vehicle_activity_add/vehicle_activity_add_new.dart';
import 'package:fleet_management/screen/vehicle_activity/vehicle_activity_list_view_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_alert_dialog.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../component/color_config.dart';
import '../../utils/url.dart';
import '../../widget/custom_button.dart';

class VehicleActivityListViewScreen extends StatefulWidget {
  const VehicleActivityListViewScreen({super.key});

  @override
  State<VehicleActivityListViewScreen> createState() => _VehicleActivityListViewScreenState();
}

class _VehicleActivityListViewScreenState extends State<VehicleActivityListViewScreen> {
  final VehicleActivityListViewController _controller = Get.put(VehicleActivityListViewController());

  final ScrollController _scrollController = ScrollController();

  bool _isConnected = true;

  Future<void> _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = (connectivityResult != ConnectivityResult.none);
    });
  }

  String addAccess = '';
  String editAccess = '';
  String viewAccess = '';
  String deleteAccess = '';
  double labelFontSize = 13;
  double valueFontSize = 14;

  @override
  void initState() {
    super.initState();
    addAccess = Get.arguments?['FlagAddAccess'];
    editAccess = Get.arguments?['FlagEditAccess'];
    viewAccess = Get.arguments?['FlagViewAccess'];
    deleteAccess = Get.arguments?['FlagDeleteAccess'];

    _checkConnectivity();

    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.fetchData(_controller.searchController.text);
          }
        });
      }
    });
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
      _controller.fetchData(_controller.searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (_controller.snackbarShow) {
          Get.closeAllSnackbars();
        }

        HomeController controller = Get.put(HomeController());
        try {
          await Future.wait([
            controller.fetchMenuData(),
            controller.fetchSiteNameAPICall(),
            controller.fetchDashboardData(PreferenceUtils.getLoginSiteId()),
            controller.fetchNotificationData(),
          ]);
        } catch (error) {
          printData("error", error);
          CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString());
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          title: '${PreferenceUtils.getTitleName()} Activity',
        ),
        body: Obx(() {
          return _isConnected
              ? RefreshIndicator(
                  onRefresh: () async {
                    _controller.currentPage.value = 1;
                    await _controller.fetchData('');
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _controller.searchController,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    labelText: "Search",
                                    prefixIcon: const Icon(Icons.search),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 45,
                                width: 70,
                                child: CustomButtonWithoutLoading(
                                  buttonText: 'Go',
                                  onPressed: () {
                                    _controller.currentPage = 1.obs;
                                    if (_controller.currentPage.value == 1) {
                                      _controller.craneActivityList.clear();
                                    }
                                    _controller.fetchData(_controller.searchController.text);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _controller.isLoading.value && _controller.craneActivityList.isEmpty
                              ? const Center(
                                  child: CircularProgressIndicator(),
                                )
                              : _controller.craneActivityList.isEmpty
                                  ? Container(
                                      constraints: const BoxConstraints(minHeight: 400),
                                      child: Center(
                                        child: Text(
                                          _controller.statusCode == 0
                                              ? Constants.timeOutMsg
                                              : _controller.statusCode == 204
                                                  ? Constants.noDataMsg
                                                  : Constants.somethingWrongMsg,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      controller: _scrollController,
                                      itemCount: _controller.craneActivityList.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index < _controller.craneActivityList.length) {
                                          return Container(
                                            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(16),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: getColorWithOpacity(Colors.grey, 0.5),
                                                  spreadRadius: 0,
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                            child: _listUI(_controller.craneActivityList[index]),
                                          );
                                        } else {
                                          if (_controller.isLoading.value) {
                                            return const Padding(
                                              padding: EdgeInsets.all(10),
                                              child: Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            );
                                          } else {
                                            return const SizedBox();
                                          }
                                        }
                                      },
                                    ),
                        ],
                      ),
                    ),
                  ),
                )
              : CustomMsgShow(
                  imagePath: 'assets/images/ic_no_internet.png',
                  buttonText: 'Retry',
                  msgText: Constants.networkTitleMsg,
                  additionalText: Constants.networkMsg,
                  onPressed: () {},
                );
        }),
        floatingActionButton: Visibility(
          visible: addAccess.toLowerCase() == 'true',
          child: FloatingActionButton(
            onPressed: () {
              if (_controller.craneNoListFinal.isNotEmpty) {
                Get.to(() => const VehicleActivityAddScreen(), arguments: {
                  "VehicleActivityID": "",
                  "operation": "add",
                });
              } else {
                CustomSnackBarHelper.showGetXCustomSnackBar(
                    message:
                        '${PreferenceUtils.getTitleName()} activity is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()}.');
              }
            },
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  Widget _listUI(CraneActivityListModel item) {
    var image = item.image ?? '';
    if (image.isEmpty) {
      image = imgNoPhoto;
    }
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(color: getColorWithOpacity(Colors.grey, 0.5), spreadRadius: 0, blurRadius: 2, offset: const Offset(0, 1)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: NetworkImageHandler(imageUrl: image, fit: BoxFit.contain),
            ),
          ),
        ),
        const SizedBox(
          width: 20,
        ),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              CustomListRow(
                  label: '${PreferenceUtils.getTitleName()} Activity No', value: item.craneActivityPrefix.toString() + item.craneActivityNo.toString()),
              CustomListRow(label: 'Site Name', value: item.mstrSiteName),
              CustomListRow(label: '${PreferenceUtils.getTitleName()} No', value: item.craneRegistrationNumber),
              CustomListRow(label: 'Activity Time', value: item.activityDate),
              CustomListRow(label: 'Remarks', value: item.remarks),
              const Visibility(visible: false, child: SizedBox(height: 10)),
              Visibility(
                visible: true,
                child: Row(
                  children: [
                    Visibility(
                      visible: true,
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.black,
                            icon: const Icon(Icons.settings_suggest_outlined),
                            onPressed: () {
                              _controller.fetchCraneActivityByID(item.craneActivityID ?? '');
                              if (_controller.isGetById.value) {
                                _statusUpdateBottomSheet(_controller.craneActivityByIdList[0]);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: viewAccess.toLowerCase() == 'true',
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                            icon: const Icon(Icons.visibility),
                            onPressed: () {
                              Get.to(() => const VehicleActivityAddScreen(), arguments: {
                                'VehicleNo': item.craneRegistrationNumber,
                                'VehicleActivityID': item.craneActivityID,
                                'VehicleID': item.mstrCraneID,
                                'operation': "view",
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          editAccess.toLowerCase() == 'true' && item.dayWiseEditAccess.toString().toLowerCase() == 'true' && item.isEditOrDelete == '1',
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Get.to(() => const VehicleActivityAddScreen(), arguments: {
                                'VehicleNo': item.craneRegistrationNumber,
                                'VehicleActivityID': item.craneActivityID,
                                'VehicleID': item.mstrCraneID,
                                'operation': 'edit',
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          deleteAccess.toLowerCase() == 'true' && item.dayWiseEditAccess.toString().toLowerCase() == 'true' && item.isEditOrDelete == '1',
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: Colors.red,
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => CustomDialog(
                                  title: "Alert!",
                                  message: "Are you sure you want to delete item?",
                                  cancelButtonText: "No",
                                  logoutButtonText: "Yes",
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _controller.deleteFinalMachineActivityAPICall(
                                      item.craneActivityID ?? '',
                                      PreferenceUtils.getLoginUserName(),
                                      item.craneActivityPrefix.toString() + item.craneActivityNo.toString(),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _statusUpdateBottomSheet(CraneActivityListModel item) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter bottomSheetState) {
            return IntrinsicHeight(
              child: Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: ColorConfig.white,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                  boxShadow: [
                    BoxShadow(color: getColorWithOpacity(Colors.grey, 0.5), spreadRadius: 2, blurRadius: 5, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTitleText2(visible: true, text: 'Crane Engine Details (Crane No: ${item.craneRegistrationNumber})'),
                    Visibility(
                      visible: item.caIsPrimaryEngine == "1",
                      child: _primaryEngineDetails(item),
                    ),
                    Visibility(visible: item.caIsSecondaryEngine == "1", child: _secondoryEngineDetails(item)),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              buttonText: 'Close',
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              isLoading: false,
                              btnHeight: 40,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _secondoryEngineDetails(CraneActivityListModel item) {
    return Column(
      children: [
        const Text('Secondary Engine Details', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        CustomListRow(label: "HMR", value: item.secondaryEngineCurrentHMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _primaryEngineDetails(CraneActivityListModel item) {
    return Column(
      children: [
        const Text('Primary Engine Details', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        CustomListRow(label: "HMR", value: item.primaryEngineCurrentHMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(label: "KMR", value: item.primaryEngineCurrentKMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        const SizedBox(height: 15),
      ],
    );
  }
}
