import 'package:file_picker/file_picker.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/permission.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'advance_request_add_controller.dart';

class AdvanceRequestAddScreen extends StatefulWidget {
  const AdvanceRequestAddScreen({super.key});

  @override
  State<AdvanceRequestAddScreen> createState() => _AdvanceRequestAddScreenState();
}

class _AdvanceRequestAddScreenState extends State<AdvanceRequestAddScreen> {
  final AdvanceRequestAddController _controller =
      Get.put(AdvanceRequestAddController(Get.arguments['AdvanceRequestID'].toString(), Get.arguments['operation'].toString()));
  String operation = "";
  double labelFontSize = 14;
  double valueFontSize = 14;
  bool disableSiteDropdown = false;
  bool disableCraneDropdown = false;

  Future<String?> yourFilePickerMethod() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {});
      String filePath = result.files.single.path!;
      _controller.docNameController.text = result.files.single.name;
      _controller.docName.text = result.files.single.name;
      _controller.extension = ".${result.files.single.extension}";
      _controller.base64String = await CustomPermission.convertFileToBase64(filePath);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    var advReqId = _controller.advanceRequestId;
    operation = Get.arguments['operation'].toString();
    if (operation == 'edit') {
      _controller.isEditable = true;
    }
    if (advReqId.isNotEmpty && advReqId != "0") {
      _controller.advanceRequestId = advReqId;
    } else {
      _controller.advanceRequestId = '0';
      _controller.advanceRequestPrefix.value = "";

      _controller.advanceRequestNo.value = "";
      _controller.advReqDtController.text = CustomDatePicker.currentDate();
    }
  }

  @override
  void dispose() {
    _controller.advReqDtController.dispose();
    _controller.remarkController.dispose();
    _controller.docNameController.dispose();

    _controller.expDetailsAmountController.dispose();
    _controller.expenseDetailsNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
            appBar: CustomAppBar(
              title: Get.arguments['title'].toString(),
            ),
            body: operation == 'view' ? Obx(() => _buildViewUi()) : Obx(() => _buildUI())),
        Obx(() {
          if (_controller.isLoading.value) {
            return const Center(child: CustomProgressDialog());
          } else {
            return const SizedBox.shrink();
          }
        }),
      ],
    );
    // : _buildUI());
  }

  Widget _buildViewUi() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        children: [
          CustomListRow(
            label: 'Advance Request No',
            value: _controller.advanceRequestPrefix.value + _controller.advanceRequestNo.value,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          CustomListRow(
            label: 'Site Name',
            value: _controller.siteDropdownText,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          CustomListRow(
            label: 'Crane No',
            value: _controller.craneRegistrationNumber.value,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          CustomListRow(
            label: 'Request Date',
            value: _controller.advReqDtController.text,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          Visibility(
              visible: _controller.remarkController.text.isNotEmpty,
              child: CustomListRow(
                label: 'Remarks',
                value: _controller.remarkController.text,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              )),
          CustomListRow(
            label: 'Approved ?',
            value: _controller.isApproved.value.toLowerCase() == 'true' ? 'Yes' : 'No',
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          CustomListRow(
            label: _controller.isApproved.value.toLowerCase() == 'true' ? 'Approved Reason' : 'UnApproved Reason',
            value: _controller.isApproved.value.toLowerCase() != 'true' ? _controller.unApproveRemarks.value : _controller.approveRemarks.value,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          Visibility(
              visible: _controller.approveDate.value != 'null' && _controller.approveDate.value != '',
              child: CustomListRow(
                label: 'Approved Date',
                value: _controller.approveDate.value,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              )),
          Visibility(
              visible: _controller.docNameController.text.isNotEmpty,
              child: SizedBox(
                height: 30,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    launchUrl(Uri.parse(_controller.docNameController.text), mode: LaunchMode.externalApplication).then((success) {
                      if (!success) {
                        throw Exception('Could not launch ${_controller.docNameController.text}');
                      }
                    }).catchError((e) {
                      printData("error", e);
                    });
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
                    shape: WidgetStateProperty.all<OutlinedBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        textAlign: TextAlign.center,
                        "View Or Download Bill Of Copy",
                        style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      const Icon(size: 22, Icons.download, color: Colors.white)
                    ],
                  ),
                ),
              )),
          Obx(() => Visibility(
              visible: _controller.advReqAddList.isNotEmpty,
              child: Column(
                children: [
                  Divider(
                    thickness: 1,
                    color: Theme.of(context).primaryColor,
                  ),
                  Text(
                    'Expense Details',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  Divider(
                    thickness: 1,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ))),
          Obx(() => Visibility(
              visible: _controller.advReqAddList.isNotEmpty,
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _controller.advReqAddList.length,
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
                    child: _listUIView2(index),
                  );
                },
              ))),
        ],
      ),
    );
  }

  Widget _buildUI() {
    _controller.advReqNoController.text = _controller.advanceRequestPrefix.value + _controller.advanceRequestNo.value;

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
        child: Column(
          children: [
            Visibility(
                visible: _controller.advanceRequestId != "0" && _controller.isEditable,
                child: TextFormField(
                  enabled: false,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(500),
                  ],
                  controller: _controller.advReqNoController,
                  decoration: InputDecoration(
                    labelText: 'Advance Request No',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  ),
                )),
            Visibility(visible: _controller.advanceRequestId != "0", child: const SizedBox(height: 23)),
            Obx(() => _siteFromDropdownFun()),
            const SizedBox(height: 23),
            _craneNoDropdownFun(),
            const SizedBox(height: 23),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _advReqDtFun()),
              ],
            ),
            const SizedBox(height: 23),
            TextFormField(
              enabled: true,
              controller: _controller.remarkController,
              maxLines: null,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(500),
              ],
              decoration: InputDecoration(
                labelText: 'Remarks',
                prefixIcon: const Icon(Icons.message),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
            const SizedBox(height: 23),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    readOnly: true,
                    maxLines: 1,
                    onTap: () {
                      setState(() {
                        yourFilePickerMethod();
                      });
                    },
                    controller: _controller.isEditable ? _controller.docName : _controller.docNameController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            if (_controller.isEditable) {
                              _controller.docName.text = '';
                              _controller.docName.clear();
                            }
                            if (_controller.docNameController.text.isNotEmpty) {
                              _controller.docNameController.text = '';
                              _controller.docNameController.clear();
                            } else {
                              yourFilePickerMethod();
                            }
                          });
                        },
                        icon: _controller.docNameController.text.isNotEmpty
                            ? const Icon(Icons.close, color: ColorConfig.lightPrimaryColor)
                            : const Icon(Icons.attach_file, color: ColorConfig.black),
                        tooltip: 'Pause',
                      ),
                      hintMaxLines: 1,
                      labelText: 'Attachment Name',
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                Visibility(
                  visible: _controller.isEditable,
                  child: const SizedBox(
                    width: 10,
                  ),
                ),
                Visibility(
                    visible: _controller.isEditable,
                    child: InkWell(
                        onTap: () {
                          launchUrl(Uri.parse(_controller.docNameController.text), mode: LaunchMode.externalApplication).then((success) {
                            if (!success) {
                              throw Exception('Could not launch ${_controller.docNameController.text}');
                            }
                          }).catchError((e) {
                            printData("error", e);
                          });
                        },
                        child: Container(
                          height: 45,
                          width: 45,
                          decoration: BoxDecoration(
                            color: ColorConfig.lightPrimaryColor,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: getColorWithOpacity(Colors.grey, 0.5),
                                spreadRadius: 0,
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.remove_red_eye,
                            color: Colors.white,
                          ),
                        ))),
                Visibility(
                  visible: false,
                  child: SizedBox(
                    width: 150,
                    child: CustomButtonWithoutLoading(
                        buttonText: 'Choose File',
                        onPressed: () {
                          setState(() {
                            // yourFilePickerMethod();
                          });
                        }),
                  ),
                ),
              ],
            ),
            Visibility(
                visible: _controller.isDisable,
                child: const SizedBox(
                  height: 15,
                )),
            Visibility(
                visible: _controller.isDisable && _controller.advanceRequestId == "0",
                child: CustomButton(
                  buttonText:
                      // _controller.advanceRequestId != "0" ? 'Add' : 'Submit',
                      "Continue",
                  onPressed: () {
                    _validationClubNew(true);
                  },
                  isLoading: false,
                )),
            Obx(() => Visibility(
                visible: _controller.advReqAddList.isNotEmpty || !_controller.isDisable,
                child: Column(
                  children: [
                    Divider(
                      thickness: 1,
                      color: Theme.of(context).primaryColor,
                    ),
                    Text(
                      'Expense Details',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    Divider(
                      thickness: 1,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ))),
            Visibility(
                visible: _controller.isDisable,
                child: const SizedBox(
                  height: 10,
                )),
            Row(
              children: [
                Expanded(
                    child: Column(
                  children: [
                    Obx(() => _headNameDropDown()),
                    Visibility(visible: !_controller.isDisable || _controller.isEditable, child: const SizedBox(height: 10)),
                    Visibility(
                      visible: !_controller.isDisable || _controller.isEditable,
                      child: TextFormField(
                        enabled: true,
                        maxLines: null,
                        controller: _controller.expDetailsAmountController,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(500),
                          FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*\.?[0-9]*$')),
                        ],
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          _handleAmount();
                        },
                        decoration: InputDecoration(
                          errorText: _controller.expAmountErrorText.isNotEmpty ? _controller.expAmountErrorText : null,
                          labelText: 'Amount',
                          prefixIcon: const Icon(Icons.currency_rupee),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        ),
                      ),
                    ),
                    Visibility(visible: !_controller.isDisable || _controller.isEditable, child: const SizedBox(height: 10)),
                    Visibility(
                      visible: !_controller.isDisable || _controller.isEditable,
                      child: TextFormField(
                        enabled: true,
                        onChanged: (val) {
                          _handleNotes();
                        },
                        maxLines: null,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(500),
                        ],
                        controller: _controller.expenseDetailsNotesController,
                        decoration: InputDecoration(
                          errorText: _controller.expNotesErrorText.isNotEmpty ? _controller.expNotesErrorText : null,
                          labelText: 'Notes',
                          prefixIcon: const Icon(Icons.message),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                            child: Visibility(
                          visible: !_controller.isDisable || _controller.isEditable,
                          child: AbsorbPointer(
                            absorbing: false,
                            child: _controller.advanceRequestDetailsId != "0"
                                ? ElevatedButton.icon(
                                    onPressed: () {
                                      _validationClubExpenseDetails();
                                    },
                                    icon: Icon(Icons.add, color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white),
                                    // Plus icon
                                    label: Text('Add', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
                                    // Button label
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
                                      shape: WidgetStateProperty.all<OutlinedBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8.0), // Adjust the radius as needed
                                        ),
                                      ),
                                    ),
                                  )
                                : ElevatedButton(
                                    onPressed: () {},
                                    style: ButtonStyle(
                                      backgroundColor: WidgetStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
                                      shape: WidgetStateProperty.all<OutlinedBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8.0), // Adjust the radius as needed
                                        ),
                                      ),
                                    ),
                                    child: Text('Update', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
                                  ),
                          ),
                        )),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Visibility(
                          visible: !_controller.isDisable || _controller.isEditable,
                          child: AbsorbPointer(
                            absorbing: false,
                            child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _handleClearField();
                                  });
                                },
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
                                  shape: WidgetStateProperty.all<OutlinedBorder>(
                                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                                  ),
                                ),
                                child: Text('Clear', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white))),
                          ),
                        )),
                      ],
                    ),
                  ],
                )),
                const SizedBox(width: 10),
              ],
            ),
            Obx(() => _uiLineDetailsShow()),
          ],
        ),
      ),
    );
  }

  Widget _uiLineDetailsShow() {
    return Column(
      children: [
        if (_controller.advReqAddList.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _controller.advReqAddList.length,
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
                child: _listUI(index), // Your widget inside the Container
              );
            },
          ),
        if (_controller.advReqAddList.isNotEmpty)
          const SizedBox(
            height: 23,
          ),
        if (_controller.advReqAddList.isNotEmpty)
          Visibility(
            visible: operation != 'view',
            child: CustomButton(
              buttonText: 'Finish',
              onPressed: () async {
                _validationClubNew(false);
              },
              isLoading: false,
            ),
          ),
      ],
    );
  }

  Widget _listUI(int index) {
    return Column(
      children: [
        CustomListRow(
          label: 'Expense Head Name',
          value: _controller.advReqAddList[index]['ExpenseHeadName'],
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        CustomListRow(
          label: 'Amount',
          value: _controller.advReqAddList[index]['Amount'] ?? "",
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        CustomListRow(
          label: 'Notes',
          value: _controller.advReqAddList[index]['Notes'] ?? "",
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        Row(
          children: [
            Visibility(
              visible: true,
              child: Expanded(
                child: SizedBox(
                  child: IconButton(
                      padding: const EdgeInsets.all(10.0),
                      highlightColor: Colors.transparent,
                      onPressed: () async {
                        setState(() {
                          _controller.headNameDropdownText = _controller.advReqAddList[index]['ExpenseHeadName'];
                          _controller.headNameDropdownID = _controller.advReqAddList[index]['ExpenseHeadID'];
                          _controller.expDetailsAmountController.text = _controller.advReqAddList[index]['Amount'];
                          _controller.expenseDetailsNotesController.text = _controller.advReqAddList[index]['Notes'];
                          _controller.advanceRequestDetailsId = _controller.advReqAddList[index]["AdvanceRequestDetailsID"];
                        });
                      },
                      icon: const Icon(
                        Icons.edit,
                      )),
                ),
              ),
            ),
            Visibility(
                visible: true,
                child: Expanded(
                  child: SizedBox(
                    child: IconButton(
                        padding: const EdgeInsets.all(10.0),
                        highlightColor: Colors.transparent,
                        onPressed: () async {
                          try {
                            await _controller.deleteExpenseListAPICall(
                              _controller.advReqAddList[index]["AdvanceRequestDetailsID"],
                              _controller.advReqAddList[index]["AdvanceRequestID"],
                              _controller.advReqAddList[index]["ExpenseHeadID"],
                              _controller.advReqAddList[index]["ExpenseHeadName"],
                              _controller.advReqAddList[index]["Amount"],
                              _controller.advReqAddList[index]["Notes"],
                            );
                          } catch (e) {
                            printData("error", e);
                            CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
                          }
                        },
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        )),
                  ),
                ))
          ],
        ),
        const SizedBox(
          height: 5,
        )
      ],
    );
  }

  Widget _listUIView2(int index) {
    return Column(
      children: [
        CustomListRow(
          label: 'Expense Head Name',
          value: _controller.advReqAddList[index]['ExpenseHeadName'],
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        CustomListRow(
          label: 'Amount',
          value: _controller.advReqAddList[index]['Amount'],
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        CustomListRow(
          label: 'Notes',
          value: _controller.advReqAddList[index]['Notes'],
          labelFontSize: 13,
          valueFontSize: 14,
        ),
        const SizedBox(
          height: 5,
        )
      ],
    );
  }

  void _validationClubExpenseDetails() async {
    if (_controller.headNameDropdownID == null) {
      printData("title", "headNameDropdownID");
      setState(() {
        _controller.expHeadNameErrorText = 'Please enter expense header name !!';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.expDetailsAmountController.text.isEmpty) {
      printData("title", "expDetailsAmountController");
      setState(() {
        _controller.expAmountErrorText = 'Please enter amount !!';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.expenseDetailsNotesController.text.isEmpty) {
      printData("title", "expenseDetailsNotesController");
      setState(() {
        _controller.expNotesErrorText = 'Please enter notes !!';
        _controller.borderColor = Colors.red;
      });
    } else {
      try {
        await _controller.advanceRequestDetailsSaveOrEditAPI(
            context,
            _controller.advanceRequestDetailsId,
            _controller.advanceRequestId,
            _controller.headNameDropdownID.toString(),
            _controller.headNameDropdownText,
            _controller.expDetailsAmountController.text,
            _controller.expenseDetailsNotesController.text);
        if (mounted) {
          setState(() {
            _handleClearField();
          });
        }
      } catch (e) {
        printData("error", e);
        CustomSnackBarHelper.showGetXCustomSnackBarCatch(message: e.toString());
      }
    }
  }

  Widget _headNameDropDown() {
    return Visibility(
        visible: !_controller.isDisable || _controller.isEditable,
        child: DropdownButtonFormField<String>(
          decoration: InputDecoration(
              isDense: false,
              labelText: "Expense head name",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              errorText: _controller.expHeadNameErrorText.isNotEmpty ? _controller.expHeadNameErrorText : null,
              errorMaxLines: 2),
          hint: const Text(
            "Select Head Name",
            style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal),
          ),
          value: _controller.headNameDropdownID,
          onChanged: (newValue) {
            setState(() {
              _controller.headNameDropdownID = newValue;
              _handleHeadName();

              final selectedItem = _controller.headNameListFinal.firstWhere((item) => item.value == newValue);
              _controller.headNameDropdownText = selectedItem.text ?? '';
            });
          },
          items: _controller.headNameListFinal.map((data) {
            return DropdownMenuItem<String>(
              value: data.value,
              child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
            );
          }).toList(),
        ));
  }

  Widget _siteFromDropdownFun() {
    disableSiteDropdown = _controller.siteListFinal.length <= 1;
    if (disableSiteDropdown) {
      _controller.siteDropdownID.value = (_controller.siteListFinal.isNotEmpty ? _controller.siteListFinal.first.value : null) ?? '';

      _controller.siteDropdownText = (_controller.siteListFinal.isNotEmpty ? _controller.siteListFinal.first.text ?? '' : '');
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "Site Name",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.siteDropdownErrorText.isNotEmpty ? _controller.siteDropdownErrorText : null),
      hint: const Text('Selected Site Name', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.siteDropdownID.value.isEmpty
          ? null // Ensure it's `null` when unselected
          : _controller.siteDropdownID.value,
      onChanged: disableSiteDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.siteDropdownID.value = newValue!;
                _controller.fetchCraneNoDropdownAPICall(newValue);
                _handleSiteFrom();
                final selectedItem = _controller.siteListFinal.firstWhere((item) => item.value == newValue);
                _controller.siteDropdownText = selectedItem.text ?? '';
              });
            },
      items: _controller.siteListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(
            data.text ?? '', // Display the actual text value
            style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal),
          ),
        );
      }).toList(),
    );
  }

  Widget _craneNoDropdownFun() {
    disableCraneDropdown = _controller.craneNoListFinal.length <= 1;
    if (disableCraneDropdown) {
      _controller.craneNoDropdownID = (_controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.value : null) ?? '';
    }

    _controller.craneNoDropdownID = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.value : '';

    if (_controller.craneNoDropdownID != '') {
      _controller.vehicleNoDropdownText = (_controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.text.toString() : null) ?? '';
    }
    if (_controller.advanceRequestId.isNotEmpty) {
      if (_controller.advanceRequestId != '0' && _controller.craneNoListFinal.isNotEmpty) {
        _controller.craneNoDropdownID = _controller.craneNoListFinal
            .firstWhere(
              (item) => item.text == _controller.vehicleNoDropdownText,
            )
            .value;
      }
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "${PreferenceUtils.getTitleName()} No",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.craneDropdownErrorText.isNotEmpty ? _controller.craneDropdownErrorText : null),
      hint: Text('Selected ${PreferenceUtils.getTitleName()} No', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.craneNoDropdownID ?? (_controller.craneNoListFinal.length <= 1 ? _controller.craneNoDropdownID : ''),
      onChanged: disableCraneDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.craneNoDropdownID = newValue!;
                _handleCraneNo();
                final selectedItem = _controller.craneNoListFinal.firstWhere(
                  (item) => item.value == newValue,
                );
                _controller.vehicleNoDropdownText = selectedItem.text ?? '';
              });
            },
      items: _controller.craneNoListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _advReqDtFun() {
    return GestureDetector(
      onTap: () async {
        if (operation != 'view') {
          CustomDatePicker.allDateEnable(context, _controller.advReqDtController);
        }
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.advReqDtController,
        decoration: InputDecoration(
            labelText: 'Request Date',
            prefixIcon: const Icon(Icons.date_range),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.advReqDtErrorText.isNotEmpty ? _controller.advReqDtErrorText : null),
        //style: const TextStyle(color: Colors.black),
        style: TextStyle(
            color: _controller.advanceRequestId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  void _validationClubNew(bool isNewInsert) async {
    if (_controller.siteDropdownID.value.isEmpty) {
      setState(() {
        _controller.siteDropdownErrorText = 'Please select site from';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.craneNoDropdownID == "" || _controller.craneNoDropdownID == null) {
      setState(() {
        _controller.craneDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.advReqDtController.text.isEmpty) {
      setState(() {
        _controller.advReqDtErrorText = 'Please select Request date';
        _controller.borderColor = Colors.red;
      });
    } else {
      await _controller.insertFinalAdvanceRequestAPICall(
          _controller.advanceRequestId,
          _controller.advanceRequestPrefix.value,
          _controller.advanceRequestNo.value,
          _controller.siteDropdownID.toString(),
          _controller.craneNoDropdownID.toString(),
          _controller.advReqDtController.text,
          _controller.remarkController.text,
          _controller.base64String,
          _controller.extension!,
          PreferenceUtils.getLoginUserName(),
          PreferenceUtils.getLoginUserId(),
          PreferenceUtils.getLoginFinancialYear());

      if (mounted) {
        if (!isNewInsert) {
          Navigator.of(context).pop(true);
        }
        setState(() {
          _controller.isDisable = false;
        });
      }
    }
  }

  void _handleCraneNo() {
    if (_controller.craneNoDropdownID == null) {
      setState(() {
        _controller.craneDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.craneDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleSiteFrom() {
    if (_controller.siteDropdownID.value == '') {
      setState(() {
        _controller.siteDropdownErrorText = 'Please select site name';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.siteDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleHeadName() {
    if (_controller.headNameDropdownID == null) {
      setState(() {
        _controller.expHeadNameErrorText = "Please enter head name";
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.expHeadNameErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleAmount() {
    if (_controller.expDetailsAmountController.text.isEmpty) {
      setState(() {
        _controller.expAmountErrorText = "Please enter amount";
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.expAmountErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleNotes() {
    if (_controller.expenseDetailsNotesController.text.isEmpty) {
      setState(() {
        _controller.expNotesErrorText = "Please enter notes";
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.expNotesErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleClearField() {
    _controller.headNameDropdownID = null;
    _controller.expDetailsAmountController.clear();
    _controller.expenseDetailsNotesController.clear();
    _controller.advanceRequestDetailsId = '';
    _controller.expDetailsAmountController.text = "";
    _controller.expenseDetailsNotesController.text = "";
  }
}
