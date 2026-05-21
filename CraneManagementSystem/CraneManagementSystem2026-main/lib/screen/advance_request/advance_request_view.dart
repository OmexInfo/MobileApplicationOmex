import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/screen/advance_request/advance_request_add/advance_request_add.dart';
import 'package:fleet_management/screen/advance_request/advance_request_view_controller.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdvanceRequestScreenView extends StatefulWidget {
  const AdvanceRequestScreenView({super.key});

  @override
  State<AdvanceRequestScreenView> createState() => _AdvanceRequestScreenState();
}

class _AdvanceRequestScreenState extends State<AdvanceRequestScreenView> {
  final AdvanceRequestViewController _controller = Get.put(AdvanceRequestViewController());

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
  String approveAccess = 'false';
  String unApproveAccess = 'false';

  @override
  void initState() {
    super.initState();
    _checkConnectivity();

    addAccess = Get.arguments?['FlagAddAccess'];
    editAccess = Get.arguments?['FlagEditAccess'];
    viewAccess = Get.arguments?['FlagViewAccess'];
    deleteAccess = Get.arguments?['FlagDeleteAccess'];
    approveAccess = Get.arguments?['FlagApproveAccess'];
    unApproveAccess = Get.arguments?['FlagUnApproveAccess'];

    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.fetchAdvanceReqList(_controller.searchController.text);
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
    if (_scrollController.position.maxScrollExtent == _scrollController.offset &&
        _controller.currentPage.value <= _controller.totalPages.value) {
      _controller.fetchAdvanceReqList(_controller.searchController.text);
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
            controller.fetchDashboardData(
              PreferenceUtils.getLoginSiteId(),
            ),
            controller.fetchNotificationData(),
          ]);
        } catch (error) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString(), backgroundColor: Colors.red);
        }
      },
      child: Stack(
        children: [
          Scaffold(
              appBar: const CustomAppBar(
                title: 'Advance Request',
              ),
              body: Obx(() {
                return _isConnected
                    ? RefreshIndicator(
                        onRefresh: () async {
                          _controller.currentPage.value = 1;
                          await _controller.fetchAdvanceReqList('');
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                            child: Column(
                              children: [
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
                                            _controller.advanceReqList.clear();
                                          }
                                          _controller.fetchAdvanceReqList(_controller.searchController.text);
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Handling loading, empty data, and the list
                                _controller.isLoading.value && _controller.advanceReqList.isEmpty
                                    ? const Center(child: CircularProgressIndicator())
                                    : _controller.advanceReqList.isEmpty
                                        ? Container(
                                            constraints: const BoxConstraints(minHeight: 450),
                                            child: Center(
                                              child: Text(_controller.statusCode == 0
                                                  ? Constants.timeOutMsg
                                                  : _controller.statusCode == 204
                                                      ? Constants.noDataMsg
                                                      : Constants.somethingWrongMsg),
                                            ),
                                          )
                                        : SizedBox(
                                            height: MediaQuery.of(context).size.height, // Set the height of the ListView
                                            child: ListView.builder(
                                              controller: _scrollController,
                                              itemCount: _controller.advanceReqList.length + 1,
                                              itemBuilder: (context, index) {
                                                if (index < _controller.advanceReqList.length) {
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
                                                      padding: EdgeInsets.all(10),
                                                      child: Center(child: CircularProgressIndicator()),
                                                    );
                                                  } else {
                                                    return const SizedBox();
                                                  }
                                                }
                                              },
                                            ),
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
                  onPressed: () async {
                    if (_controller.vehicleNoListFinal.isNotEmpty) {
                      final result = await Get.to(() => const AdvanceRequestAddScreen(),
                          arguments: {"AdvanceRequestID": "0", "title": "Advance Request Add", "operation": "add"});

                      if (result == true) {
                        _controller.fetchAdvanceReqList("");
                      }
                    } else {
                      CustomSnackBarHelper.showGetXCustomSnackBar(
                          message:
                              'Advance Request is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()} or sites to transfer the ${PreferenceUtils.getTitleName().toLowerCase()}.');
                    }
                  },
                  child: const Icon(Icons.add),
                ),
              )),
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

  Widget _listUI(int index) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              CustomListRow(
                label: 'Advance Request No',
                value: (_controller.advanceReqList[index]['AdvanceRequestPrefix']) +
                    _controller.advanceReqList[index]['AdvanceRequestNo'],
                labelFontSize: 13,
                valueFontSize: 14,
              ),
              CustomListRow(
                label: 'Advance Request Date',
                value: _controller.advanceReqList[index]['AdvanceRequestDate'] ?? '',
                labelFontSize: 13,
                valueFontSize: 14,
              ),
              CustomListRow(
                label: 'Site Name',
                value: _controller.advanceReqList[index]['SiteName'] ?? '',
                labelFontSize: 13,
                valueFontSize: 14,
              ),
              CustomListRow(
                label: 'Crane No',
                value: _controller.advanceReqList[index]['CraneRegistrationNumber'] ?? '',
                labelFontSize: 13,
                valueFontSize: 14,
              ),
              Visibility(
                visible: true,
                child: Row(
                  children: [
                    Visibility(
                      visible: approveAccess.toLowerCase() == 'true' &&
                          _controller.advanceReqList[index]['IsApproved'].toString().toLowerCase() == 'false',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.thumb_up),
                        onPressed: () {
                          showRemarkDialog(
                            context,
                            index,
                          );
                        },
                      )),
                    ),
                    Visibility(
                      visible: unApproveAccess.toLowerCase() == 'true' &&
                          _controller.advanceReqList[index]['IsApproved'].toString().toLowerCase() == 'true',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.thumb_down),
                        onPressed: () {
                          showRemarkDialog(
                            context,
                            index,
                          );
                        },
                      )),
                    ),
                    Visibility(
                      visible: deleteAccess.toLowerCase() == 'true' &&
                          _controller.advanceReqList[index]['IsApproved'].toString().toLowerCase() == 'false',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          showDialogForDelete(index);
                        },
                      )),
                    ),
                    Visibility(
                      visible: editAccess.toLowerCase() == 'true' &&
                          _controller.advanceReqList[index]['IsApproved'].toString().toLowerCase() == 'false',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final result = await Get.to(() => const AdvanceRequestAddScreen(), arguments: {
                            "title": "Edit Advance Request",
                            'operation': 'edit',
                            "AdvanceRequestID": _controller.advanceReqList[index]['AdvanceRequestID'],
                          });
                          if (result == true) {
                            _controller.fetchAdvanceReqList("");
                          }
                        },
                      )),
                    ),
                    Visibility(
                      visible: viewAccess.toLowerCase() == 'true',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.remove_red_eye),
                        onPressed: () {
                          Get.to(() => const AdvanceRequestAddScreen(), arguments: {
                            "AdvanceRequestID": _controller.advanceReqList[index]['AdvanceRequestID'],
                            "title": "View Advance Request",
                            "operation": 'view',
                          });
                        },
                      )),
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

  void showRemarkDialog(BuildContext context, int index) {
    var status = _controller.advanceReqList[index]['IsApproved'].toString().toLowerCase();
    final TextEditingController textFieldController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Container(
            padding: const EdgeInsets.all(12.0),
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Alert !!!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  status == 'true' ? "Do you want to Unapprove this remark?" : "Do you want to Approve this remark?",
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: textFieldController,
                  decoration: InputDecoration(
                    hintText: "Enter remark here!!",
                    hintStyle: const TextStyle(color: Colors.black38),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: const BorderSide(color: Colors.black38, width: 1)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        var newStatus = false;
                        if (status == "True" || status == "true") {
                          newStatus = false;
                        } else if (status == "False" || status == "false") {
                          newStatus = true;
                        }
                        if (textFieldController.text == "") {
                          CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please enter remark !!!");
                          return;
                        }
                        _controller.advanceReqList[index]['IsApproved'] = newStatus.toString();
                        printData("test---->", "go to req");

                        _controller.advanceReqConfirmation(
                            _controller.advanceReqList[index]['AdvanceRequestID'],
                            _controller.advanceReqList[index]['AdvanceRequestPrefix'],
                            _controller.advanceReqList[index]['AdvanceRequestNo'],
                            PreferenceUtils.getLoginUserName(),
                            newStatus.toString(),
                            textFieldController.text);

                        Navigator.of(context).pop();
                      },
                      child: Text(
                        status == 'true' ? 'Unapprove' : 'Approve',
                        style: const TextStyle(fontSize: 16, color: Colors.red),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        "Cancel",
                        style: TextStyle(fontSize: 16, color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showDialogForDelete(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            width: double.minPositive,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Alert !!!",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Do you want to delete this request?",
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        _controller.deleteAdvanceReq(
                          _controller.advanceReqList[index]['AdvanceRequestID'],
                          _controller.advanceReqList[index]['AdvanceRequestPrefix'],
                          _controller.advanceReqList[index]['AdvanceRequestNo'],
                          PreferenceUtils.getLoginUserName(),
                        );
                        _controller.advanceReqList.removeAt(index);
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
