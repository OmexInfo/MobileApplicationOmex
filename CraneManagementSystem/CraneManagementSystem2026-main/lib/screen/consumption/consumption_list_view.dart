import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/model/consumption_list_model.dart';
import 'package:fleet_management/screen/consumption/consumption_list_view_controller.dart';

import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/widget/custom_alert_dialog.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/app_utils.dart';
import '../../utils/preference_utils.dart';
import '../../utils/url.dart';
import 'consumption_add/consumption_add.dart';

class ConsumptionListViewScreen extends StatefulWidget {
  const ConsumptionListViewScreen({super.key});

  @override
  State<ConsumptionListViewScreen> createState() => _ConsumptionListViewScreenState();
}

class _ConsumptionListViewScreenState extends State<ConsumptionListViewScreen> {
  final ConsumptionListViewController _controller = Get.put(ConsumptionListViewController());

  final ScrollController _scrollController = ScrollController();

  bool _isConnected = true; // Assume connected initially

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
  double labelFontSize = 12;
  double valueFontSize = 13;

  @override
  void initState() {
    // TODO: implement initState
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

  Future<void> _scrollListener() async {
    if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
      await _controller.fetchData(_controller.searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: true,
        onPopInvoked: (didPop) async {
          if (_controller.snackBarShow) {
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
            CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString());
          }
        },
        child: Stack(children: [
          Scaffold(
            appBar: const CustomAppBar(
              title: 'Consumption',
            ),
            body: Obx(() {
              return _isConnected
                  ? RefreshIndicator(
                      onRefresh: () async {
                        _controller.currentPage.value = 1;
                        await _controller.fetchData('');
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                        children: [
                          // Search Row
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
                                      _controller.consumptionList.clear();
                                    }
                                    _controller.fetchData(_controller.searchController.text);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Display List or Empty Message
                          if (_controller.consumptionList.isEmpty)
                            Center(
                              child: Text(
                                _controller.statusCode.value == 0
                                    ? Constants.timeOutMsg
                                    : _controller.statusCode.value == 204
                                        ? Constants.noDataMsg
                                        : Constants.somethingWrongMsg,
                              ),
                            )
                          else
                            // Render the list
                            ListView.builder(
                              shrinkWrap: true,
                              // Allows ListView to adapt to its content height
                              physics: const NeverScrollableScrollPhysics(),
                              controller: _scrollController,
                              itemCount: _controller.consumptionList.length,
                              itemBuilder: (context, index) {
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
                                  child: _listUI(index), // Your widget inside the container
                                );
                              },
                            ),
                        ],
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
                    Get.to(() => const ConsumptionAddScreen(), arguments: {'ConsumptionID': "", "operation": "add"});
                  } else {
                    CustomSnackBarHelper.showGetXCustomSnackBar(
                        message:
                            'Consumption is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()}.');
                  }
                },
                child: const Icon(Icons.add),
              ),
            ),
          ),
          Obx(() {
            if (_controller.isLoading.value) {
              return const Center(
                child: CustomProgressDialog(),
              );
            } else {
              return const SizedBox.shrink();
            }
          }),
        ]));
  }

  Widget _listUI(int index) {
    var item = _controller.consumptionList[index];
    var image = item.image;
    if (image == null || image.isEmpty) {
      image = imgNoPhoto;
    }
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                  color: getColorWithOpacity(Colors.grey, 0.5),
                  spreadRadius: 0,
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: NetworkImageHandler(imageUrl: image, fit: BoxFit.contain),
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              CustomListRow(
                label: 'Consumption No',
                value: item.consumptionPrefix.toString() + item.consumptionNo.toString(),
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              CustomListRow(
                label: 'Site Name',
                value: item.mstrSiteName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              CustomListRow(
                label: '${PreferenceUtils.getTitleName()} No',
                value: item.craneRegistrationNumber,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              CustomListRow(
                label: 'Consumption Type',
                value: item.consumptionName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              /*      CustomListRow(
                label: 'Feed In Date',
                value: CustomDatePicker.convertDateFormatInputOutputDate(item.dateOfConsumption.toString()),
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),*/
              CustomListRow(
                label: 'Feed In Time',
                value: item.dateOfConsumption.toString(),
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              CustomListRow(
                label: 'Feed In Type',
                value: item.feedInType,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
              CustomListRow(
                label: 'Remarks',
                value: item.remarks,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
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
                            onPressed: () async {
                              await _controller.fetchConsumptionDetail(item.consumptionID.toString());
                              if (_controller.consumptionItem.value != null) {
                                _statusUpdateBottomSheet(_controller.consumptionItem.value!);
                              } else {
                                CustomSnackBarHelper.showGetXCustomSnackBar(message: "Failed to fetch details. Try again.");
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
                              Get.to(() => const ConsumptionAddScreen(), arguments: {"ConsumptionID": item.consumptionID, "operation": "view"});
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible:
                          (editAccess.toLowerCase() == 'true' || item.dayWiseEditAccess.toString().toLowerCase() == 'true') && item.isEditOrDelete == '1',
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Get.to(() => const ConsumptionAddScreen(), arguments: {"ConsumptionID": item.consumptionID, "operation": "edit"});
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: (deleteAccess.toLowerCase() == 'true' || item.dayWiseEditAccess.toString().toLowerCase() == 'true') &&
                          item.isEditOrDelete == '1',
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
                                  onPressed: () async {
                                    Navigator.pop(context);
                                    _controller.isLoading.value = true;
                                    await _controller.deleteFinalFlueFeedingAPICall(index);
                                    _controller.isLoading.value = false;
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

  void _statusUpdateBottomSheet(ConsumptionData item) {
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
              // Half the height of the screen
              child: Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: ColorConfig.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: getColorWithOpacity(Colors.grey, 0.5),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTitleText2(visible: true, text: 'Crane Engine Details (Crane No: ${item.craneRegistrationNumber})'),
                    CustomListRow(
                      label: "Consumption No",
                      value: item.consumptionPrefix.toString() + item.consumptionNo.toString(),
                      labelFontSize: 15,
                      valueFontSize: 15,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Visibility(
                      visible: item.isPrimaryEngine == "1",
                      child: _primaryEngineDetails(item),
                    ),
                    Visibility(visible: item.isSecondaryEngine == "1", child: _secondoryEngineDetails(item)),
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

  Widget _secondoryEngineDetails(ConsumptionData item) {
    return Column(
      children: [
        const Text(
          'Secondary Engine Details',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 10,
        ),
        CustomListRow(
          label: "HMR",
          value: item.secondaryEngineCurrentHMR,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "UOM",
          value: item.secondaryEngineUOMName,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Quantity",
          value: item.secondaryEngineQty,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Rate",
          value: item.secondaryEngineRate,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Amount",
          value: item.secondaryEngineAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 20,
        ),
      ],
    );
  }

  Widget _primaryEngineDetails(ConsumptionData item) {
    return Column(
      children: [
        const Text(
          'Primary Engine Details',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(
          height: 10,
        ),
        CustomListRow(
          label: "HMR",
          value: item.primaryEngineCurrentHMR,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "KMR",
          value: item.primaryEngineCurrentKMR,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "UOM",
          value: item.primaryEngineUOMName,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Quantity",
          value: item.primaryEngineQty,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Rate",
          value: item.primaryEngineRate,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 5,
        ),
        CustomListRow(
          label: "Amount",
          value: item.primaryEngineAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        const SizedBox(
          height: 15,
        ),
      ],
    );
  }
}
