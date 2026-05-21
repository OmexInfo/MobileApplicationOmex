import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/screen/expense_entry/expense_entry_add/expense_entry_add.dart';
import 'package:fleet_management/screen/expense_entry/expense_entry_view_controller.dart';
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

class ExpenseEntryScreenView extends StatefulWidget {
  const ExpenseEntryScreenView({super.key});

  @override
  State<ExpenseEntryScreenView> createState() => _ExpenseEntryScreenState();
}

class _ExpenseEntryScreenState extends State<ExpenseEntryScreenView> {
  final ExpenseEntryViewController _controller = Get.put(ExpenseEntryViewController());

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

  double labelFontSize = 13;
  double valueFontSize = 14;

  @override
  void initState() {
    super.initState();
    addAccess = Get.arguments?['FlagAddAccess'];
    editAccess = Get.arguments?['FlagEditAccess'];
    viewAccess = Get.arguments?['FlagViewAccess'];
    deleteAccess = Get.arguments?['FlagDeleteAccess'];
    approveAccess = Get.arguments?['FlagApproveAccess'];
    unApproveAccess = Get.arguments?['FlagUnApproveAccess'];

    _checkConnectivity();

    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.getExpenseEntryListAPI(_controller.searchController.text, false);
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
    _controller.searchController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
      _controller.getExpenseEntryListAPI(_controller.searchController.text, false);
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
          printData("Error IN Menu", error);
        }
      },
      child: Stack(children: [
        Scaffold(
          appBar: const CustomAppBar(
            title: 'Expense Entry',
          ),
          body: Obx(() {
            return _isConnected
                ? RefreshIndicator(
                    onRefresh: () async {
                      await _controller.getExpenseEntryListAPI('', true);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min, // Ensure the Column only takes as much space as it needs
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
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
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
                                        _controller.expenseEntryList.clear();
                                      }
                                      _controller.getExpenseEntryListAPI(_controller.searchController.text, true);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Updated ListView.builder handling
                            _controller.isLoading.value && _controller.expenseEntryList.isEmpty
                                ? const Center(child: CircularProgressIndicator())
                                : _controller.expenseEntryList.isEmpty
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
                                        itemCount: _controller.expenseEntryList.length + 1,
                                        shrinkWrap: true,
                                        // Ensure the ListView shrinks to fit its content
                                        physics: const NeverScrollableScrollPhysics(),
                                        // Disable ListView's scrolling since the parent already scrolls
                                        itemBuilder: (context, index) {
                                          if (index < _controller.expenseEntryList.length) {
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
                  _controller.fetchSiteNameAPICall().then((isFetch) async {
                    if (_controller.siteListFinal.isNotEmpty) {
                      final result = await Get.to(() => const ExpenseEntryAddScreen(), arguments: {
                        "ExpenseEntryID": "0",
                        "operation": "add",
                        "title": "Add Expense Entry",
                      });
                      if (result == true) {
                        _controller.getExpenseEntryListAPI("", false);
                      }
                    } else {
                      CustomSnackBarHelper.showGetXCustomSnackBar(
                          message:
                              'Expense Entry is not possible at this time because there are no available ${PreferenceUtils.getTitleName().toLowerCase()}.');
                    }
                  });
                },
                child: const Icon(Icons.add),
              )),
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
      ]),
    );
  }

  Widget _listUI(int index) {
    var item = _controller.expenseEntryList[index];
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Column(
            children: [
              CustomListRow(
                  label: 'Expense Entry No.',
                  value: (item.expenseEntryPrefix) + item.expenseEntryNo,
                  labelFontSize: labelFontSize,
                  valueFontSize: valueFontSize),
              CustomListRow(label: 'Expense Entry Date', value: item.expenseEntryDate, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
              CustomListRow(label: 'Site Name', value: item.siteName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
              CustomListRow(label: 'Crane No', value: item.craneRegistrationNumber, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
              CustomListRow(label: 'Net Amount', value: item.netAmount ?? '', labelFontSize: labelFontSize, valueFontSize: valueFontSize),
              Visibility(
                visible: true,
                child: Row(
                  children: [
                    Visibility(
                      visible: approveAccess.toLowerCase() == 'true' &&
                          item.isApproved.toString().toLowerCase() == 'false' &&
                          item.needtoHideOperation.toString().toLowerCase() == 'false',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.thumb_up),
                        onPressed: () {
                          showRemarkDialog(context, index);
                        },
                      )),
                    ),
                    Visibility(
                      visible: unApproveAccess.toLowerCase() == 'true' &&
                          item.isApproved.toString().toLowerCase() == 'true' &&
                          item.needtoHideOperation.toString().toLowerCase() == 'false',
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
                          item.isApproved.toString().toLowerCase() == 'false' &&
                          item.needtoHideOperation.toString().toLowerCase() == 'false',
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
                          item.isApproved.toString().toLowerCase() == 'false' &&
                          item.needtoHideOperation.toString().toLowerCase() == 'false',
                      child: Expanded(
                          child: IconButton(
                        color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Get.to(() => const ExpenseEntryAddScreen(), arguments: {
                            "operation": "edit",
                            "title": "Edit Expense Entry",
                            "ExpenseEntryID": item.expenseEntryID,
                          });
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
                          Get.to(() => const ExpenseEntryAddScreen(), arguments: {
                            "title": "View Expense Entry",
                            "operation": 'view',
                            "ExpenseEntryID": item.expenseEntryID,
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
    var item = _controller.expenseEntryList[index];
    var status = item.isApproved.toString().toLowerCase();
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
                const Text("Alert !!!", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                Text(status == 'true' ? "Do you want to unapprove this entry?" : "Do you want to approve this entry?",
                    style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                TextField(
                  controller: textFieldController,
                  decoration: InputDecoration(
                      hintText: "Enter remark here!!",
                      hintStyle: const TextStyle(color: Colors.black38),
                      enabledBorder:
                          OutlineInputBorder(borderRadius: BorderRadius.circular(5.0), borderSide: const BorderSide(color: Colors.black38, width: 1))),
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
                          CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please Enter Remark !!");
                          return;
                        }
                        item.isApproved = newStatus.toString();
                        _controller.expEntryConfirmation(item.expenseEntryID, item.expenseEntryPrefix, item.expenseEntryNo,
                            PreferenceUtils.getLoginUserName(), newStatus.toString(), textFieldController.text, index);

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
    var item = _controller.expenseEntryList[index];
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
                const Text("Alert !!!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                const Text("Do you want to delete this entry?", style: TextStyle(fontSize: 16), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        final result = await _controller.deleteExpenseEntryApi(
                          item.expenseEntryID,
                          item.expenseEntryPrefix,
                          item.expenseEntryNo,
                          PreferenceUtils.getLoginUserName(),
                        );
                        if (result) {
                          Navigator.of(context).pop();

                          _controller.getExpenseEntryListAPI('', true);
                        }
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
                      child: const Text("Cancel", style: TextStyle(color: Colors.red)),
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
