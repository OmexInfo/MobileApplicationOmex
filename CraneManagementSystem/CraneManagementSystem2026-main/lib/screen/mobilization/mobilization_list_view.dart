import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_alert_dialog.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_mobilization_dialog.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_time_format.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../component/color_config.dart';
import '../../utils/app_utils.dart';
import '../../widget/custom_button.dart';
import '../../widget/custom_progress_dialog.dart';
import 'mobilization_add/mobilization_add.dart';
import 'mobilization_list_view_controller.dart';

class MobilizationListViewScreen extends StatefulWidget {
  const MobilizationListViewScreen({super.key});

  @override
  State<MobilizationListViewScreen> createState() => _MobilizationListViewScreenState();
}

class _MobilizationListViewScreenState extends State<MobilizationListViewScreen> {
  final MobilizationListViewController _controller = Get.put(MobilizationListViewController());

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

  @override
  void initState() {
    super.initState();
    addAccess = Get.arguments?['FlagAddAccess'];
    editAccess = Get.arguments?['FlagEditAccess'];
    viewAccess = Get.arguments?['FlagViewAccess'];
    deleteAccess = Get.arguments?['FlagDeleteAccess'];

    _scrollController.addListener(_scrollListener);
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
            CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString());
          }
        },
        child: Stack(children: [
          Scaffold(
            appBar: const CustomAppBar(
              title: 'Mobilization',
            ),
            body: Obx(() {
              return _isConnected
                  ? RefreshIndicator(
                      onRefresh: () async {
                        _controller.currentPage.value = 1;
                        _controller.fetchData('');
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min, // Added to prevent infinite height issues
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
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  SizedBox(
                                    height: 45,
                                    width: 70,
                                    child: CustomButtonWithoutLoading(
                                      buttonText: 'Go',
                                      onPressed: () {
                                        _controller.currentPage = 1.obs;
                                        if (_controller.currentPage.value == 1) {
                                          _controller.mobilizationList.clear();
                                        }
                                        _controller.fetchData(_controller.searchController.text);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              // Removed Expanded and adjusted ListView.builder
                              _controller.isLoading.value && _controller.mobilizationList.isEmpty
                                  ? const Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : _controller.mobilizationList.isEmpty
                                      ? Container(
                                          constraints: const BoxConstraints(minHeight: 450),
                                          child: Center(
                                            child: Text(
                                              _controller.statusCode.value == 0
                                                  ? Constants.timeOutMsg
                                                  : _controller.statusCode.value == 204
                                                      ? Constants.noDataMsg
                                                      : Constants.somethingWrongMsg,
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          controller: _scrollController,
                                          shrinkWrap: true,
                                          // Ensures ListView only takes required height
                                          physics: const NeverScrollableScrollPhysics(),
                                          // Delegates scroll to parent
                                          itemCount: _controller.mobilizationList.length + 1,
                                          itemBuilder: (context, index) {
                                            if (index < _controller.mobilizationList.length) {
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
                                                child: _listUI(index),
                                              );
                                            } else {
                                              if (_controller.isLoading.value) {
                                                return const Padding(
                                                  padding: EdgeInsets.symmetric(vertical: 16),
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
                  if (_controller.vehicleNoListFinal.isNotEmpty && _controller.siteToListFinal.isNotEmpty) {
                    Get.to(() => const MobilizationAddScreen(), arguments: {'MobilizationID': '', "operation": "add"});
                  } else {
                    CustomSnackBarHelper.showGetXCustomSnackBar(
                        message:
                            'Mobilization is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()} or sites to transfer the ${PreferenceUtils.getTitleName().toLowerCase()}.');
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
    var item = _controller.mobilizationList[index];
    var image = item.image;
    if (image == null || image.isEmpty) {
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
              child: NetworkImageHandler(
                imageUrl: image,
                fit: BoxFit.contain,
              ),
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
              CustomListRow(label: 'Mobilization No', value: (item.mobilizationPrefix.toString() + item.mobilizationNo.toString())),
              CustomListRow(label: '${PreferenceUtils.getTitleName()} No', value: item.craneRegistrationNumber),
              CustomListRow(label: 'From Site', value: item.mstrFromSiteName),
              CustomListRow(label: 'To Site', value: item.mstrToSiteName),
              CustomListRow(label: 'Movement Start Dt', value: item.movementStartDate),
              CustomListRow(label: 'Movement End Dt', value: item.movementEndDate),
              CustomListRow(label: 'Remarks', value: item.remarks),
              CustomListRow(label: 'Request By', value: item.userName),
              const CustomListRow(label: 'Received By', value: ""),
              Visibility(
                visible: item.isReceived.toString().toLowerCase() == 'true' || item.isReceived == '1',
                child: CustomListRow(label: 'Receive Remarks', value: item.receiveRemarks),
              ),
              Visibility(
                  visible: item.isReceived.toString().toLowerCase() == 'true' || item.isReceived == '1',
                  child: CustomListRow(
                      label: 'Is Received',
                      value: item.isReceived.toString().toLowerCase() == 'false' || item.isReceived == '0' ? 'No' : 'Yes',
                      valueColor: Colors.red)),
              const Visibility(
                visible: true,
                child: SizedBox(
                  height: 10,
                ),
              ),
              Visibility(
                visible: true,
                child: Row(
                  children: [
                    Visibility(
                      visible: viewAccess.toLowerCase() == 'true',
                      child: Expanded(
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                            icon: const Icon(Icons.visibility),
                            onPressed: () {
                              Get.to(() => const MobilizationAddScreen(), arguments: {'MobilizationID': item.mobilizationID, "operation": "view"});
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                        visible: ((item.isReceived.toString().toLowerCase() == 'false' && item.isTransferAccess.toString().toLowerCase() == "1") ||
                            item.isReceived.toString().toLowerCase() == 'false' && PreferenceUtils.getIsAdmin().toLowerCase() == 'true'),
                        child: Expanded(
                            flex: 1,
                            child: SizedBox(
                              height: 30,
                              child: GestureDetector(
                                onTap: () {
                                  _statusUpdateBottomSheet(index);
                                },
                                child: Image.asset(
                                  'assets/icon/ic_delivery_truck.png',
                                  height: 24,
                                  width: 24,
                                ),
                              ),
                            ))),
                    Visibility(
                      visible: editAccess.toLowerCase() == 'true' &&
                              (item.isEditDeleteTrue.toString().toLowerCase() == "1" && item.isReceived.toString().toLowerCase() == 'false') ||
                          (item.isReceived.toString().toLowerCase() == 'false' && PreferenceUtils.getIsAdmin().toLowerCase() == "true"),
                      child: Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 30,
                          child: IconButton(
                            highlightColor: Colors.transparent,
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              Get.to(() => const MobilizationAddScreen(), arguments: {'MobilizationID': item.mobilizationID, "operation": "edit"});
                            },
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: deleteAccess.toLowerCase() == 'true' &&
                              (item.isEditDeleteTrue.toString().toLowerCase() == "1" && item.isReceived.toString().toLowerCase() == 'false') ||
                          (item.isReceived.toString().toLowerCase() == 'false' && PreferenceUtils.getIsAdmin().toLowerCase() == "true"),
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
                                    _controller.deleteFinalMachineReLocationAPICall(index);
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
              const SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _statusUpdateBottomSheet(int index) {
    var item = _controller.mobilizationList[index];

    TextEditingController remarksController = TextEditingController();
    TextEditingController endDtController = TextEditingController();
    TextEditingController endTimeController = TextEditingController();

    endDtController.text = CustomDatePicker.currentDate();
    endTimeController.text = CustomTimePicker.currentTime24();

    DateFormat dateFormat = DateFormat('dd/MM/yyyy');
    DateFormat timeFormat = DateFormat('HH:mm');

    String startDtController = CustomDatePicker.convertDateFormatInputOutputDate(item.movementStartDate);
    String startTimeController = CustomDatePicker.convertDateFormatInputOutputTime(item.movementStartDate);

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
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom), // Moves UI when keyboard is open
              child: FractionallySizedBox(
                heightFactor: 0.5, // Half the height of the screen
                child: SingleChildScrollView(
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
                        const Center(
                          child: CustomTitleText2(visible: true, text: "Confirmation For Received"),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DateTextFormField(
                                dateController: endDtController,
                                labelText: 'Date',
                                hintText: 'Select date',
                                datePlaceholder: 'Date',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TimeTextFormField(
                                timeController: endTimeController,
                                labelText: 'Time',
                                hintText: 'Select time',
                                timePlaceholder: 'Time',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          enabled: true,
                          controller: remarksController,
                          maxLines: null,
                          textInputAction: TextInputAction.done,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(500),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Enter received remarks',
                            prefixIcon: const Icon(Icons.message),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  buttonText: 'Submit',
                                  onPressed: () async {
                                    try {
                                      {
                                        if (endDtController.text.isEmpty) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please select received date');
                                        } else if (endTimeController.text.isEmpty) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please select received time');
                                        } else if (dateFormat.parse(endDtController.text).isBefore(dateFormat.parse(startDtController))) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'End date cannot be less than start date');
                                        } else if (endDtController.text == startDtController) {
                                          if (timeFormat.parse(endTimeController.text).isBefore(timeFormat.parse(startTimeController))) {
                                            CustomSnackBarHelper.showGetXCustomSnackBar(message: 'End time cannot be less than start time');
                                          } else if (remarksController.text.isEmpty) {
                                            CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please enter received remarks');
                                          } else {
                                            Navigator.pop(context);
                                            _controller.receivedMachineAPIData(
                                                context, index, remarksController.text, "${endDtController.text} ${endTimeController.text}");
                                          }
                                        } else if (remarksController.text.isEmpty) {
                                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please enter received remarks');
                                        } else {
                                          Navigator.pop(context);
                                          _controller.receivedMachineAPIData(
                                              context, index, remarksController.text, "${endDtController.text} ${endTimeController.text}");
                                        }
                                      }
                                    } catch (e) {
                                      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                                    }
                                  },
                                  isLoading: false,
                                  isDisable: false,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CustomButton(
                                  buttonText: 'Cancel',
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  isLoading: false,
                                  isDisable: false,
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
            );
          },
        );
      },
    );
  }
}
