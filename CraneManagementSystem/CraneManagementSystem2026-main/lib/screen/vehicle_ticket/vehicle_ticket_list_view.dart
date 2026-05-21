import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/screen/vehicle_ticket/vehicle_ticket_view/vehicle_ticket_view.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_alert_dialog.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_icon_button.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_time_format.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../widget/custom_button.dart';
import 'vehicle_ticket_add/vehicle_ticket_add.dart';
import 'vehicle_ticket_list_view_controller.dart';

class VehicleTicketListViewScreen extends StatefulWidget {
  const VehicleTicketListViewScreen({super.key});

  @override
  State<VehicleTicketListViewScreen> createState() => _VehicleTicketListViewScreenState();
}

class _VehicleTicketListViewScreenState extends State<VehicleTicketListViewScreen> {
  final VehicleTicketListViewController _controller = Get.put(VehicleTicketListViewController());

  final ScrollController _scrollController = ScrollController();
  var ticketStatus = ''.obs;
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

  bool _isBtnLoading = false;
  bool _isBtnDisableSubmit = false;

  bool _isBtnDisableStatusSubmit = false;
  bool _isBtnStatusLoading = false;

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
            _controller.fetchData(_controller.searchController.text, _controller.selectedStatus);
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
      _controller.fetchData(_controller.searchController.text, _controller.selectedStatus);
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

          if (kDebugMode) {
            print("Dash controller All API calls completed");
          }
        } catch (error) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString());
        }
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: CustomAppBar(
              title: '${PreferenceUtils.getTitleName()} Ticket',
            ),
            body: Obx(() {
              return _isConnected
                  ? RefreshIndicator(
                      onRefresh: () async {
                        _controller.currentPage.value = 1;
                        await _controller.fetchData(_controller.searchController.text, _controller.selectedStatus);
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _statusDropdownFun(),
                              const SizedBox(height: 10),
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
                                          _controller.craneTicketList.clear();
                                        }
                                        _controller.fetchData(_controller.searchController.text, _controller.selectedStatus);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _controller.isLoading.value && _controller.craneTicketList.isEmpty
                                  ? const Center(child: CircularProgressIndicator())
                                  : _controller.craneTicketList.isEmpty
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
                                          controller: _scrollController,
                                          itemCount: _controller.craneTicketList.length + 1,
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            if (index < _controller.craneTicketList.length) {
                                              return Container(
                                                margin: const EdgeInsets.all(5),
                                                padding: const EdgeInsets.all(20),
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
                                                  padding: EdgeInsets.all(10),
                                                  child: Center(child: CircularProgressIndicator()),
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
            floatingActionButton: _floatingBtn(),
          ),
          Obx(() {
            if (_controller.isLoading.value) {
              return const Center(child: CustomProgressDialog());
            } else {
              return const SizedBox.shrink();
            }
          }),
        ],
      ),
    );
  }

  Widget _statusDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        isDense: false,
        labelText: "Status",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.black),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.black),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
      style: const TextStyle(color: Colors.black),
      value: _controller.selectedStatus,
      onChanged: _onStatusChanged,
      items: _controller.statues.map<DropdownMenuItem<String>>((String status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Text(status),
        );
      }).toList(),
    );
  }

  void _onStatusChanged(String? newValue) {
    setState(() {
      _controller.selectedStatus = newValue!;
      if (_controller.selectedStatus.isNotEmpty) {
        _controller.currentPage = 1.obs;
        if (_controller.currentPage.value == 1) {
          _controller.craneTicketList.clear();
        }
        _controller.fetchData(_controller.searchController.text, _controller.selectedStatus);
      }
    });
  }

  Widget _floatingBtn() {
    return Visibility(
      visible: addAccess.toLowerCase() == 'true',
      child: FloatingActionButton(
        onPressed: () {
          if (_controller.craneNoListFinal.isNotEmpty) {
            Get.to(() => const VehicleTicketAddScreen(), arguments: {
              'VehicleTicketID': "",
            });
          } else {
            CustomSnackBarHelper.showGetXCustomSnackBar(
                message:
                    '${PreferenceUtils.getTitleName()} ticket is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()}.');
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _listUI(int index) {
    var item = _controller.craneTicketList[index];
    var image = item['Image'] ?? '';
    if (image.isEmpty) {
      image = imgNoPhoto;
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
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
                child: NetworkImageHandler(
                  imageUrl: image,
                  fit: BoxFit.cover,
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
                      label: '${PreferenceUtils.getTitleName()} Ticket No',
                      value: (_controller.craneTicketList[index]['CraneTicketPrefix'] +
                              _controller.craneTicketList[index]['CraneTicketNo'] +
                              ' - ' +
                              _controller.craneTicketList[index]['Username']) ??
                          ""),
                  CustomListRow(label: 'Site Name', value: _controller.craneTicketList[index]['MstrSiteName'] ?? ''),
                  CustomListRow(label: '${PreferenceUtils.getTitleName()} No', value: _controller.craneTicketList[index]['CraneRegistrationNumber'] ?? ""),
                  CustomListRow(label: 'Ticket Type', value: _controller.craneTicketList[index]['Ticket_Type'] ?? ''),
                  CustomListRow(label: 'Ticket Header', value: _controller.craneTicketList[index]['TicketHeader'] ?? ''),
                  CustomListRow(label: 'Description', value: _controller.craneTicketList[index]['Description']),
                  CustomListRow(label: 'Status', value: _controller.craneTicketList[index]['Status'] ?? ''),
                  CustomListRow(label: 'Priority', value: _controller.craneTicketList[index]['Priority'] ?? ''),
                  Visibility(
                    visible: _controller.craneTicketList[index]['AssineeName'] != '',
                    child: CustomListRow(label: 'Assign By', value: _controller.craneTicketList[index]['AssineeName'] ?? ''),
                  ),
                  Visibility(
                    visible: _controller.craneTicketList[index]['AssigneeRemarks'] != '',
                    child: CustomListRow(label: 'Assign Remarks', value: _controller.craneTicketList[index]['AssigneeRemarks'] ?? ''),
                  ),

                ],
              ),
            ),
          ],
        ),
        Visibility(
          visible: true,
          child: Row(
            children: [
              Visibility(
                visible: viewAccess.toLowerCase() == 'true',
                child: Expanded(
                    child: IconButton(
                      color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                      icon: const Icon(Icons.visibility),
                      onPressed: () {
                        Get.to(() => const VehicleTicketViewScreen(), arguments: {
                          'VehicleTicketID': _controller.craneTicketList[index]['CraneTicketID'],
                        });
                      },
                    )),
              ),
              Visibility(
                visible: editAccess.toLowerCase() == 'true' &&
                    _controller.craneTicketList[index]['Status'].toString().toUpperCase() != 'Close'.toUpperCase(),
                child: Expanded(
                    child: IconButton(
                      color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Get.to(() => const VehicleTicketAddScreen(), arguments: {
                          'VehicleTicketID': _controller.craneTicketList[index]['CraneTicketID'],
                          'TicketTypeID': _controller.craneTicketList[index]['Ticket_TypeID'],
                          'TicketHeader': _controller.craneTicketList[index]['TicketHeader'],
                          'Description': _controller.craneTicketList[index]['Description'],
                          'VehicleID': _controller.craneTicketList[index]['MstrCraneID'],
                          'VehicleNo': _controller.craneTicketList[index]['CraneRegistrationNumber'],
                          'SiteID': _controller.craneTicketList[index]['MstrSiteID'],
                          'SiteName': _controller.craneTicketList[index]['MstrSiteName'],
                          'EmailUserID': _controller.craneTicketList[index]['EmailUserID'],
                          'Priority': _controller.craneTicketList[index]['Priority'],
                          'Status': _controller.craneTicketList[index]['Status'],
                          'TicketTypeName': _controller.craneTicketList[index]['Ticket_Type'],
                          'VehicleTicketNo': _controller.craneTicketList[index]['CraneTicketNo'],
                          'VehicleTicketPrefix': _controller.craneTicketList[index]['CraneTicketPrefix'],
                        });
                      },
                    )),
              ),
              Visibility(
                visible: _controller.craneTicketList[index]['Status'].toString().toUpperCase() != 'Close'.toUpperCase(),
                child: Expanded(
                    child: IconButton(
                      color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                      icon: const Icon(Icons.save),
                      onPressed: () {
                        _controller.commentTicketID = _controller.craneTicketList[index]['CraneTicketID'];
                        _statusUpdateBottomSheet(index);
                      },
                    )),
              ),
              Visibility(
                visible: true,
                child: Expanded(
                    child: IconButton(
                      color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                      icon: const Icon(Icons.comment),
                      onPressed: () {
                        _controller.commentTicketID = _controller.craneTicketList[index]['CraneTicketID'];
                        _controller.fetchDataComment(_controller.commentTicketID);
                        _showCommentBottomSheetGetX(
                            context,
                            '0',
                            '0',
                            _controller.craneTicketList[index]['CraneTicketID'],
                            PreferenceUtils.getLoginUserName(),
                            "0",
                            PreferenceUtils.getLoginUserId(),
                            CustomDatePicker.currentDate(),
                            "0",
                            "0",
                            _controller.craneTicketList[index]['Status'].toString().toUpperCase(),
                            index);
                      },
                    )),
              ),
              Visibility(
                visible: deleteAccess.toLowerCase() == 'true' &&
                    _controller.craneTicketList[index]['Status'].toString().toUpperCase() != 'Close'.toUpperCase(),
                child: Expanded(
                  flex: 1,
                  child: IconButton(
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
                            _controller.deleteFinalMachineTicketAPICall(
                                _controller.craneTicketList[index]['CraneTicketID'],
                                _controller.craneTicketList[index]['MstrCraneID'],
                                _controller.craneTicketList[index]['CraneTicketPrefix'],
                                _controller.craneTicketList[index]['CraneTicketNo'],
                                _controller.craneTicketList[index]['EmailUserID']);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: IconButton(
                  icon: const Icon(Icons.groups),
                  onPressed: () {
                    dynamic assignId = _controller.craneTicketList[index]['AssigneeIDs'];

                    List<String> assignedIds = (assignId is String)
                        ? assignId.split(',')
                        : (assignId is List<String>)
                        ? assignId
                        : [];

                    _controller.selectedAssignEmployeeIDs.clear();
                    if (!assignedIds.contains('0') && assignId.isNotEmpty) {
                      _controller.selectedAssignEmployeeIDs.addAll(assignedIds);
                    }

                    if (_controller.craneTicketList[index]['Status'].toLowerCase() == 'close') {
                      _assignUserMultipleBottomSheet(index, false);
                    } else {
                      _assignUserMultipleBottomSheet(index, true);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentListUI() {
    return _controller.isLoading.value && _controller.commentList.isEmpty
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : _controller.commentList.isEmpty
            ? const Center(
                child: Text('No comments yet.'),
              )
            : ListView.builder(
                shrinkWrap: true,
                itemCount: _controller.commentList.length,
                itemBuilder: (context, index) {
                  bool isLoginUserComment = _controller.commentList[index]['UserName'] == PreferenceUtils.getLoginUserName();

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isLoginUserComment ? getColorWithOpacity(ColorConfig.lightPrimaryColor, 0.65) : Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                      title: isLoginUserComment
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _controller.commentList[index]['CreatedDate'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                                Text(
                                  _controller.commentList[index]['UserName'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _controller.commentList[index]['UserName'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _controller.commentList[index]['CreatedDate'],
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                      subtitle: Text(
                        _controller.commentList[index]['Note'],
                        style: TextStyle(color: isLoginUserComment ? Colors.white : Colors.grey, fontSize: 12),
                        textAlign: isLoginUserComment ? TextAlign.right : TextAlign.left,
                      ),
                      leading: isLoginUserComment
                          ? null
                          : CircleAvatar(
                              backgroundColor: Colors.grey,
                              child: SizedBox(
                                height: 48,
                                width: 48,
                                child: ClipOval(
                                  child: Image.network(
                                    _controller.commentList[index]['ProfilePath'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: Colors.grey, // Background color for fallback
                                      alignment: Alignment.center,
                                      child: Text(
                                        _controller.commentList[index]['UserName']
                                            .toString()
                                            .characters
                                            .first
                                            .toUpperCase(), // Fallback to the first character of the username
                                        style: const TextStyle(color: Colors.white), // Optional: Styling the text
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      trailing: isLoginUserComment
                          ? CircleAvatar(
                              backgroundColor: PreferenceUtils.getIsTheme() ? Colors.white : getColorWithOpacity(Colors.black, 0.75),
                              child: SizedBox(
                                height: 40,
                                width: 40,
                                child: ClipOval(
                                  child: Image.network(
                                    _controller.commentList[index]['ProfilePath'],
                                    height: 40,
                                    width: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: Colors.grey, // Background color for fallback
                                      alignment: Alignment.center,
                                      child: Text(
                                        _controller.commentList[index]['UserName']
                                            .toString()
                                            .characters
                                            .first
                                            .toUpperCase(), // Fallback to the first character of the username
                                        style: const TextStyle(color: Colors.white), // Optional: Styling the text
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : null,
                      tileColor: isLoginUserComment ? Colors.grey[200] : null,
                      contentPadding: EdgeInsets.only(
                        left: isLoginUserComment ? 0 : 0,
                        right: isLoginUserComment ? 0 : 0,
                      ),
                    ),
                  );
                },
              );
  }

  void _showCommentBottomSheetGetX(BuildContext context, String checkListId, String ticketCommentId, String machineTicketId, String userName,
      String flagDeleted, String createdBy, String createdDate, String updateBy, String updateDate, String status, int index) {
    Get.bottomSheet(
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 0),
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          color: PreferenceUtils.getIsTheme() ? Colors.grey : Colors.white,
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
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Comment',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              const SizedBox(
                height: 10,
              ),
              Expanded(child: Obx(() => _buildCommentListUI())),
              Visibility(
                visible: _controller.craneTicketList[index]['Status'].toString().toUpperCase() != 'CLOSE',
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.grey[200],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: TextFormField(
                              enabled: true,
                              controller: _controller.writeComment,
                              maxLines: null,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(255),
                              ],
                              decoration: const InputDecoration(
                                hintText: 'Write a comment...',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Visibility(
                      visible: false,
                      child: IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () async {
                          if (_controller.writeComment.text.isEmpty) {
                            CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please enter comment.');
                          } else {
                            try {
                              await _controller.insertTicketCommentAPICall(
                                  context,
                                  checkListId,
                                  ticketCommentId,
                                  machineTicketId,
                                  userName,
                                  _controller.writeComment.text,
                                  flagDeleted,
                                  createdBy,
                                  createdDate,
                                  updateBy,
                                  updateDate,
                                  _controller.craneTicketList[index]['CraneTicketNo'],
                                  _controller.craneTicketList[index]['CraneTicketPrefix'],
                                  _controller.craneTicketList[index]['EmailUserID'],
                                  _controller.craneTicketList[index]['MstrCraneID']);
                            } catch (e) {
                              printData("title", e);
                              CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                            }
                          }
                        },
                      ),
                    ),
                    CustomIconButton(
                      onPressed: () async {
                        if (_controller.writeComment.text.isEmpty) {
                          CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please enter comment.');
                        } else {
                          try {
                            await _controller.insertTicketCommentAPICall(
                                context,
                                checkListId,
                                ticketCommentId,
                                machineTicketId,
                                userName,
                                _controller.writeComment.text,
                                flagDeleted,
                                createdBy,
                                createdDate,
                                updateBy,
                                updateDate,
                                _controller.craneTicketList[index]['CraneTicketNo'],
                                _controller.craneTicketList[index]['CraneTicketPrefix'],
                                _controller.craneTicketList[index]['EmailUserID'],
                                _controller.craneTicketList[index]['MstrCraneID']);
                          } catch (e) {
                            printData("title", e);
                            CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                          }
                        }
                      },
                      icon: Icons.send,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _assignUserMultipleBottomSheet(int index, bool isOpen) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter bottomSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.5,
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
                  children: [
                    const Text(
                      'Multiple Assign User',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        controller: ScrollController(),
                        itemCount: _controller.assignEmployeeList.length,
                        itemBuilder: (BuildContext context, int index) {
                          String employeeId = _controller.assignEmployeeList[index]['value'].toString();
                          String employeeName = _controller.assignEmployeeList[index]['Text'].toString();

                          return CheckboxListTile(
                            enabled: isOpen,
                            title: Text(employeeName),
                            value: _controller.selectedAssignEmployeeIDs.contains(employeeId),
                            onChanged: (bool? checked) {
                              bottomSheetState(() {
                                if (checked == true) {
                                  _controller.selectedAssignEmployeeIDs.add(employeeId);
                                  _controller.selectedAssignEmployeeName = employeeName;
                                } else {
                                  _controller.selectedAssignEmployeeIDs.remove(employeeId);
                                  _controller.selectedAssignEmployeeName = '';
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    Row(
                      children: [
                        Visibility(
                            visible: isOpen,
                            child: Expanded(
                              child: CustomButton(
                                buttonText: 'Assign User',
                                onPressed: () async {
                                  if (_controller.selectedAssignEmployeeIDs.isEmpty) {
                                    CustomSnackBarHelper.showGetXCustomSnackBar(
                                      message: 'Please select one assign user.',
                                    );
                                  } else {
                                    try {
                                      bottomSheetState(() {
                                        _isBtnLoading = true;
                                        _isBtnDisableSubmit = true;
                                      });
                                      var list = _controller.craneTicketList[index];
                                      await _controller.insertAssignEmployeeAPICall(
                                          context,
                                          list['CraneTicketID'],
                                          list['MstrCraneID'],
                                          list['CraneRegistrationNumber'],
                                          list['MstrSiteID'],
                                          list['EmailUserID'],
                                          list['Status'],
                                          PreferenceUtils.getLoginUserId(),
                                          CustomDatePicker.currentDate() + CustomTimePicker.currentTime24(),
                                          list['MstrSiteName'],
                                          PreferenceUtils.getLoginUserName(),
                                          list['CraneTicketNo'],
                                          list['CraneTicketPrefix'],
                                          _controller.selectedAssignEmployeeIDs.toString(),
                                          _controller.selectedAssignEmployeeName,
                                          '');

                                      if (mounted) {
                                        bottomSheetState(() {
                                          _isBtnDisableSubmit = false;
                                          _isBtnLoading = false;
                                        });
                                      }
                                    } catch (e) {
                                      CustomSnackBarHelper.showGetXCustomSnackBar(
                                        message: e.toString(),
                                      );
                                      bottomSheetState(() {
                                        _isBtnDisableSubmit = false;
                                        _isBtnLoading = false;
                                      });
                                    }
                                  }
                                },
                                isLoading: _isBtnLoading,
                                isDisable: _isBtnDisableSubmit,
                              ),
                            )),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CustomButton(
                            buttonText: 'Cancel',
                            onPressed: () {
                              _controller.selectedAssignEmployeeIDs.clear();
                              _controller.selectedAssignEmployeeName = '';
                              Navigator.pop(context);
                            },
                            isLoading: false,
                            isDisable: _isBtnDisableSubmit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 23),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _statusUpdateBottomSheet(int index) {
    String listStatus = _controller.craneTicketList[index]['Status'].toString().toUpperCase();
    ticketStatus.value = listStatus;

    final TextEditingController notesController = TextEditingController();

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
            return FractionallySizedBox(
              heightFactor: 0.5,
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
                      child: Text(
                        'Status Update',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        isDense: false,
                        prefixIcon: Icon(Icons.priority_high),
                        labelText: "Status",
                        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        border: OutlineInputBorder(),
                      ),
                      value: _controller.craneTicketList.isNotEmpty ? _controller.craneTicketList[index]['Status'].toString().toUpperCase() : 'OPEN',
                      onChanged: (newValue) {
                        bottomSheetState(() {
                          ticketStatus.value = newValue!;
                        });
                      },
                      items: <String>['OPEN', 'PENDING', 'CLOSE'].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Visibility(
                        visible: _controller.craneTicketList.isNotEmpty &&
                            _controller.craneTicketList.length > index &&
                            ticketStatus.value.toLowerCase() == 'close',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              enabled: true,
                              controller: notesController,
                              maxLines: 1,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(500),
                              ],
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                                labelText: 'Closing Remarks',
                                prefixIcon: Icon(Icons.message),
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(color: Colors.black),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Issue Category Check : ',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 5),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _controller.issueCategoryList.length,
                                shrinkWrap: true,
                                itemBuilder: (BuildContext context, int index) {
                                  var list = _controller.issueCategoryList[index];

                                  return CheckboxListTile(
                                    dense: false,
                                    visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                    title: Text(list['Text']),
                                    value: _controller.selectedIssueCategory.contains(list['value']),
                                    onChanged: (bool? checked) {
                                      bottomSheetState(() {
                                        if (checked == true) {
                                          if (!_controller.selectedIssueCategory.contains(list['value'].toString())) {
                                            if (_controller.selectedIssueCategory.isEmpty) {
                                              _controller.selectedIssueCategory = list['value'].toString();
                                            } else {
                                              _controller.selectedIssueCategory += ',${list['value']}';
                                            }
                                          }
                                        } else {
                                          List<String> values = _controller.selectedIssueCategory.split(',');
                                          values.remove(list['value'].toString());
                                          _controller.selectedIssueCategory = values.join(',');
                                        }
                                      });
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              buttonText: 'Submit',
                              onPressed: () async {
                                try {
                                  dynamic list = _controller.craneTicketList[index];
                                  if (list['Status'].toString().toLowerCase() == 'close' || ticketStatus.value.toLowerCase() == 'close') {
                                    if (notesController.text.isEmpty) {
                                      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please enter closing remarks.');
                                    } else if (_controller.selectedIssueCategory.isEmpty) {
                                      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please select issue category.');
                                    } else {
                                      if (list["AssigneeIDs"] == null || list["AssigneeIDs"] == '') {
                                        CustomSnackBarHelper.showGetXCustomSnackBar(
                                            message: 'You Need To Assign This Ticket To At Least One Assignee Before Closing It !!');
                                      } else {
                                        bottomSheetState(() {
                                          _isBtnDisableStatusSubmit = true;
                                          _isBtnStatusLoading = true;
                                        });
                                        await _controller.insertUpdateTicketAPICall(
                                            context,
                                            list['CraneTicketID'],
                                            ticketStatus.value,
                                            PreferenceUtils.getLoginUserId(),
                                            CustomDatePicker.currentDate() + CustomTimePicker.currentTime24(),
                                            PreferenceUtils.getLoginUserName(),
                                            list['CraneTicketNo'],
                                            list['CraneTicketPrefix'],
                                            list['EmailUserID'],
                                            list['MstrCraneID'],
                                            _controller.selectedIssueCategory,
                                            notesController.text);

                                        bottomSheetState(() {
                                          _isBtnDisableStatusSubmit = false;
                                          _isBtnStatusLoading = false;
                                        });
                                      }
                                    }
                                  } else {
                                    bottomSheetState(() {
                                      _isBtnDisableStatusSubmit = true;
                                      _isBtnStatusLoading = true;
                                    });
                                    await _controller.insertUpdateTicketAPICall(
                                        context,
                                        list['CraneTicketID'],
                                        ticketStatus.value,
                                        PreferenceUtils.getLoginUserId(),
                                        CustomDatePicker.currentDate() + CustomTimePicker.currentTime24(),
                                        PreferenceUtils.getLoginUserName(),
                                        list['CraneTicketNo'],
                                        list['CraneTicketPrefix'],
                                        list['EmailUserID'],
                                        list['MstrCraneID'],
                                        _controller.selectedIssueCategory,
                                        notesController.text);

                                    bottomSheetState(() {
                                      _isBtnDisableStatusSubmit = false;
                                      _isBtnStatusLoading = false;
                                    });
                                  }
                                } catch (e) {
                                  CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                                  bottomSheetState(() {
                                    _isBtnDisableStatusSubmit = false;
                                    _isBtnStatusLoading = false;
                                  });
                                }
                              },
                              isLoading: _isBtnStatusLoading,
                              isDisable: _isBtnDisableStatusSubmit,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomButton(
                              buttonText: 'Cancel',
                              onPressed: () {
                                _controller.craneTicketList[index]['Status'] = listStatus;
                                notesController.clear();
                                _controller.selectedIssueCategory = '';
                                Navigator.pop(context);
                              },
                              isLoading: false,
                              isDisable: _isBtnDisableStatusSubmit,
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
}
