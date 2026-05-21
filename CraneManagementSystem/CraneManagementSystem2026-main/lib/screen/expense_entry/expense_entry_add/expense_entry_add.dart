import 'package:file_picker/file_picker.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/permission.dart';
import 'package:fleet_management/screen/expense_entry/expense_entry_add/expense_entry_add_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_center_title_text.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class ExpenseEntryAddScreen extends StatefulWidget {
  const ExpenseEntryAddScreen({super.key});

  @override
  State<ExpenseEntryAddScreen> createState() => _ExpenseEntryAddScreenState();
}

class _ExpenseEntryAddScreenState extends State<ExpenseEntryAddScreen> {
  final ExpenseEntryAddController _controller = Get.put(ExpenseEntryAddController(Get.arguments['ExpenseEntryID'], Get.arguments['operation']));
  bool _isLoading = false;
  double labelFontSize = 13;
  double valueFontSize = 14;
  double mainTotal = 0.0;
  double remain = 0.0;
  final GlobalKey _field1Key = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNodeField1 = FocusNode();

  Future<String?> yourFilePickerMethod() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      String filePath = result.files.single.path!;
      _controller.docNameController.text = result.files.single.name;
      _controller.extension = ".${result.files.single.extension}";
      _controller.base64String = await CustomPermission.convertFileToBase64(filePath);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    var expEntryId = Get.arguments['ExpenseEntryID'].toString();
    if (expEntryId.isNotEmpty && expEntryId != "0") {
      _controller.remarksController.text = Get.arguments?['Remarks'] ?? '';
      _controller.expenseEntryId = expEntryId;
    } else {
      _controller.expenseEntryId = '0';
      _controller.expenseEntryPrefix = "";
      _controller.expenseEntryNo.value = "";

      _controller.expEntryDtController.text = CustomDatePicker.currentDate();
    }
  }

  @override
  void dispose() {
    _controller.expEntryDtController.dispose();
    _controller.invoiceController.dispose();
    _controller.remarksController.dispose();
    _controller.docNameController.dispose();
    _controller.gstNoController.dispose();
    _controller.expenseAmountController.dispose();
    _controller.expenseDetailsNotesController.dispose();
    _scrollController.dispose();
    _focusNodeField1.dispose();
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
            body: _controller.isExpenseEntryView ? Obx(() => _buildViewUi()) : _buildUI()),
        Obx(() {
          if (_controller.isLoading.value) {
            return const Center(child: CustomProgressDialog());
          } else {
            return const SizedBox.shrink();
          }
        }),
      ],
    );
  }

  Widget _buildViewUi() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        children: [
          CustomListRow(
            label: 'Expense Entry No',
            value: _controller.expenseEntryPrefix + _controller.expenseEntryNo.value,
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
            value: _controller.craneRegistrationNumber,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          CustomListRow(
            label: 'Request Date',
            value: _controller.expEntryDtController.text,
            labelFontSize: labelFontSize,
            valueFontSize: valueFontSize,
          ),
          Visibility(
              visible: _controller.remarksController.text.isNotEmpty,
              child: CustomListRow(
                label: 'Remarks',
                value: _controller.remarksController.text,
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
              visible: _controller.approvedDate.value != 'null' && _controller.approvedDate.value != '',
              child: CustomListRow(
                label: 'Approved Date',
                value: _controller.approvedDate.value,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              )),
          Visibility(
              visible: _controller.docNameController.text.isNotEmpty,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: CustomListRow(
                    label: 'Document',
                    value: "For Download Click On Icon ",
                    labelFontSize: labelFontSize,
                    valueFontSize: valueFontSize,
                  )),
                  IconButton(
                      onPressed: () {
                        launchUrl(Uri.parse(_controller.docNameController.text), mode: LaunchMode.externalApplication).then((success) {
                          if (!success) {
                            throw Exception('Could not launch ${_controller.docNameController.text}');
                          }
                        }).catchError((e) {
                          if (kDebugMode) {
                            print('Error: $e');
                          }
                        });
                      },
                      icon: const Icon(Icons.download))
                ],
              )),
          Obx(() => Visibility(
              visible: _controller.expEntryAddList.isNotEmpty,
              child: Column(
                children: [
                  Divider(
                    thickness: 1,
                    color: Theme.of(context).primaryColor,
                  ),
                  Text(
                    'Expense Entry Details',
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
          CustomListRow(
            label: "Advance Balance ",
            value: _controller.totalAdvanceBal.value,
            labelFontSize: 14,
            valueFontSize: 15,
          ),
          CustomListRow(
            label: "Remaining Balance ",
            value: double.parse(_controller.remainAdvanceBal.value).toStringAsFixed(2),
            labelFontSize: 14,
            valueFontSize: 15,
          ),
          Obx(
            () => Visibility(
                visible: _controller.expEntryAddList.isNotEmpty,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _controller.expEntryAddList.length,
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
                      child: _listUIView(index),
                    );
                  },
                )),
          ),
          Obx(() => CustomCenterTitleText(
                visible: true,
                text: "Total Net Amount : ${_controller.totalRemainNew.value}",
                txtColor: Colors.black,
              )),
        ],
      ),
    );
  }

  Widget _listUIView(int index) {
    var item = _controller.expEntryAddList[index];
    return Column(
      children: [
        CustomListRow(
          label: 'Expense Head Name',
          value: item.expenseHeadName,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Vendor Name',
          value: item.vendorName,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Vendor Category',
          value: item.vendorCategory,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'GST NO',
          value: item.gstNo,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Invoice No',
          value: item.invoiceNo,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Expense Amount',
          value: item.expenseAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'IGST Amount',
          value: item.igstAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'CGST Amount',
          value: item.cgstAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'SGST Amount',
          value: item.sgstAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Net Amount',
          value: item.netAmount,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        CustomListRow(
          label: 'Notes',
          value: item.notes,
          labelFontSize: labelFontSize,
          valueFontSize: valueFontSize,
        ),
        Visibility(
          visible: item.billOfCopy.isNotEmpty,
          child: SizedBox(
            height: 30,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                launchUrl(
                  Uri.parse(item.billOfCopy),
                  mode: LaunchMode.externalApplication,
                ).then((success) {
                  if (!success) {
                    throw Exception('Could not launch ${item.billOfCopy}');
                  }
                }).catchError((e) {
                  if (kDebugMode) {
                    print('Error: $e');
                  }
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
                    style: TextStyle(
                      color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  const Icon(
                    size: 22,
                    Icons.download,
                    color: Colors.white,
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  var isEditDetails = false.obs;
  var editBalance = "".obs;

  Widget _buildUI() {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
        child: Column(
          children: [
            Obx(() => _siteFromDropdownFun()),
            const SizedBox(height: 15),
            Obx(() => _machineNoDropdownFun()),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: _expEntryDtFun()),
              ],
            ),
            const SizedBox(height: 15),
            TextFormField(
              enabled: true,
              controller: _controller.remarksController,
              maxLines: 1,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(500),
              ],
              decoration: InputDecoration(
                errorText: _controller.remarksErrorText.isNotEmpty ? _controller.remarksErrorText : null,
                labelText: 'Remarks',
                prefixIcon: const Icon(Icons.message),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: _controller.borderColor),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
            Visibility(visible: _controller.isDisable && _controller.expenseEntryId == "0", child: const SizedBox(height: 15)),
            Visibility(
                visible: _controller.isDisable && _controller.expenseEntryId == "0",
                child: CustomButton(
                  buttonText: 'Continue',
                  onPressed: () {
                    _validationClubNew(true);
                  },
                  isLoading: _isLoading,
                )),
            CustomTitleText2(
              visible: isVisibleDetails(),
              text: 'Expense Entry Details',
            ),
            _expEntryDetailsSpace(),
            Visibility(
                visible: isVisibleDetails(),
                child: Row(
                  children: [
                    Expanded(
                        child: Column(
                      children: [
                        Obx(() => CustomListRow(
                              label: "Advance Balance ",
                              value: _controller.totalAdvanceBal.value,
                              labelFontSize: 16,
                              valueFontSize: 17,
                            )),
                        Obx(() => CustomListRow(
                              label: "Remaining Balance ",
                              value: isEditDetails.value ? editBalance.value : double.parse(_controller.remainAdvanceBal.value).toStringAsFixed(2),
                              labelFontSize: 16,
                              valueFontSize: 17,
                            )),
                        _expEntryDetailsSpace(),
                        Obx(() => _headNameDropDown()),
                        _expEntryDetailsSpace(),
                        Obx(() => _vendorNameDropdownFun()),
                        _expEntryDetailsSpace(),
                        Row(
                          children: [
                            Expanded(flex: 1, child: Obx(() => _vendorCategoryDropdownFun())),
                            const SizedBox(width: 10),
                            Expanded(flex: 1, child: Obx(() => _expEtyDetailGstNo())),
                          ],
                        ),
                        _expEntryDetailsSpace(),
                        _expEntryDetailInvoiceNo(),
                        _expEntryDetailsSpace(),
                        _expEtyDetailBillOfCopy(),
                        _expEntryDetailsSpace(),
                        _expEntryDetailsExpAmount(),
                        Obx(() => _expEntryDetailsIgstAmount()),
                        Obx(() => _expEntryDetailsCgstAmount()),
                        Obx(() => _expEntryDetailsSgstAmount()),
                        _expEntryDetailsSpace(),
                        _expEntryDetailsNetAmount(),
                        _expEntryDetailsSpace(),
                        _expEntryDetailsNotes(),
                        _expEntryDetailsSpace(),
                        _expEntryDetailsUpdateBtn(),
                      ],
                    )),
                  ],
                )),
            Obx(() => _uiLineDetailsShow()),
          ],
        ),
      ),
    );
  }

  Widget _uiLineDetailsShow() {
    return Column(
      children: [
        if (_controller.expEntryAddList.isNotEmpty)
          const SizedBox(
            height: 23,
          ),
        if (_controller.expEntryAddList.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _controller.expEntryAddList.length,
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
                child: _listUI(index),
              );
            },
          ),
        if (_controller.expEntryAddList.isNotEmpty)
          const SizedBox(
            height: 23,
          ),
        if (_controller.expEntryAddList.isNotEmpty)
          CustomButton(
            buttonText: 'Finish',
            onPressed: () async {
              _validationClubNew(false);
            },
            isLoading: _isLoading,
          ),
      ],
    );
  }

  Widget _vendorNameDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "Vendor Name",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.vendorNameDropdownErrorText.isNotEmpty ? _controller.vendorNameDropdownErrorText : null),
      hint: const Text('Select Vendor Name', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.vendorNameDropdownID ?? (_controller.vendorNameListFinal.length <= 1 ? _controller.vendorNameDropdownID : null),
      onChanged: (newValue) {
        setState(() {
          if (_controller.headNameDropdownID == null) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select expense head name");
            return;
          } else {}
          _controller.getGstNumberByVendorID(newValue.toString());
          _controller.vendorNameDropdownID = newValue;
          _handleVendorName();
          final selectedItem = _controller.vendorNameListFinal.firstWhere(
            (item) => item.value == newValue,
          );
          _controller.vendorNameDropdownText = selectedItem.text ?? '';
        });
      },
      items: _controller.vendorNameListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  bool isVisibleDetails() {
    return !_controller.isDisable || _controller.isEditable;
  }

  Widget _listUI(int index) {
    var item = _controller.expEntryAddList[index];
    return Column(
      children: [
        CustomListRow(label: 'Expense Head Name', value: item.expenseHeadName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Vendor Name', value: item.vendorName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Vendor Category', value: item.vendorCategory, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'GST NO', value: item.gstNo, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Invoice No', value: item.invoiceNo, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Expense Amount', value: item.expenseAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'IGST Amount', value: item.igstAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'CGST Amount', value: item.cgstAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'SGST Amount', value: item.sgstAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Net Amount', value: item.netAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        CustomListRow(label: 'Notes', value: item.notes, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
        Visibility(
          visible: item.billOfCopy.isNotEmpty,
          child: SizedBox(
            height: 30,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                launchUrl(
                  Uri.parse(item.billOfCopy),
                  mode: LaunchMode.externalApplication,
                ).then((success) {
                  if (!success) {
                    throw Exception('Could not launch ${item.billOfCopy}');
                  }
                }).catchError((e) {
                  if (kDebugMode) {
                    print('Error: $e');
                  }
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
                    style: TextStyle(
                      color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  const Icon(
                    size: 22,
                    Icons.download,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          children: [
            Visibility(
              visible: true,
              child: Expanded(
                child: SizedBox(
                  height: 25,
                  child: IconButton(
                    highlightColor: Colors.transparent,
                    onPressed: () async {
                      setState(() {
                        _controller.headNameDropdownID = item.expenseHeadID;
                        _controller.headNameDropdownText = item.expenseHeadName;
                        _controller.vendorNameDropdownID = item.vendorID;
                        _controller.vendorNameDropdownText = item.vendorName;
                        _controller.vendorCategoryDropdownText = item.vendorCategory;
                        _controller.gstNoController.text = item.gstNo;
                        _controller.invoiceController.text = item.invoiceNo;
                        _controller.docNameController.text = item.billOfCopy;
                        _controller.expenseAmountController.text = item.expenseAmount;
                        _controller.igstAmountController.text = item.igstAmount;
                        _controller.cgstAmountController.text = item.cgstAmount;
                        _controller.sgstAmountController.text = item.sgstAmount;
                        _controller.netAmountController.text = item.netAmount;
                        _controller.expenseDetailsNotesController.text = item.notes;
                        _controller.expenseEntryDetailsId = item.expenseEntryDetailsID;
                        var newval = (double.parse(_controller.remainAdvanceBal.value) + double.parse(item.netAmount));
                        editBalance.value = newval.toString();

                        remain = newval;
                        isEditDetails.value = true;
                        // _controller.remainAdvanceBal.value =
                      });
                      _scrollToWidget(_field1Key);
                    },
                    icon: const Icon(
                      Icons.edit,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 25,
                child: IconButton(
                  highlightColor: Colors.transparent,
                  onPressed: () async {
                    try {
                      await _controller.deleteExpenseListAPICall(index);
                    } catch (e) {
                      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                    }
                  },
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                ),
              ),
            )
          ],
        ),
        const SizedBox(
          height: 5,
        ),
      ],
    );
  }

  Widget _expEntryDetailsSpace({bool visible = true}) {
    return Visibility(visible: visible, child: const SizedBox(height: 15));
  }

  Widget _headNameDropDown() {
    return DropdownButtonFormField<String>(
      key: _field1Key,
      focusNode: _focusNodeField1,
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
          if (newValue != _controller.headNameDropdownID) {
            _controller.headNameDropdownID = newValue;

            _controller.vendorNameDropdownID = null;
            _controller.vendorNameDropdownText = '';
            _controller.gstNoController.text = '';
            _controller.getVendorNameAPICall();

            _handleHeadName();

            final selectedItem = _controller.headNameListFinal.firstWhere(
              (item) => item.value == newValue,
            );
            _controller.headNameDropdownText = selectedItem.text ?? '';
          }
        });
      },
      items: _controller.headNameListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _siteFromDropdownFun() {
    var siteList = _controller.siteListFinal;

    var isDisable = siteList.length <= 1;
    if (isDisable) {
      _controller.siteDropdownID = siteList.isNotEmpty ? siteList.first.value : null;
      _controller.siteDropdownText = (siteList.isNotEmpty ? siteList.first.text : null) ?? '';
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
      value: siteList.any((item) => item.value == _controller.siteDropdownID) ? _controller.siteDropdownID : null,
      onChanged: isDisable
          ? null
          : (newValue) {
              setState(() {
                _controller.siteDropdownID = newValue!;
                printData("params newValue ", newValue);

                _controller.fetchCraneNoAPICall(newValue);
                _handleSiteName();
                final selectedItem = siteList.firstWhere(
                  (item) => item.value == newValue,
                );
                _controller.siteDropdownText = selectedItem.text.toString();
              });
            },
      items: siteList.isNotEmpty
          ? siteList.map((data) {
              return DropdownMenuItem<String>(
                value: data.value,
                child: Text(
                  data.text.toString(),
                  style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal),
                ),
              );
            }).toList()
          : null,
    );
  }

  Widget _machineNoDropdownFun() {
    var list = _controller.craneNoList;
    var isDisable = list.length <= 1;
    if (isDisable && list.isNotEmpty) {
      _controller.craneNoDropdownID.value = list.first.value ?? '';
      _controller.craneNoDropdownText = list.first.text ?? '';
    }

    if (_controller.craneNoDropdownID.value != '') {
      _controller.craneNoDropdownText = (_controller.craneNoList.isNotEmpty ? _controller.craneNoList.first.text : null) ?? '';
    }
    if (_controller.expenseEntryId.isNotEmpty) {
      if (_controller.expenseEntryId != '0' && _controller.craneNoList.isNotEmpty) {
        _controller.craneNoDropdownID.value = _controller.craneNoList.firstWhere((item) => item.text == _controller.craneNoDropdownText).value ?? '';
      } else {}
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
          errorText: _controller.vehicleDropdownErrorText.isNotEmpty ? _controller.vehicleDropdownErrorText : null),
      hint: Text('Selected ${PreferenceUtils.getTitleName()} No', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.craneNoList.any((item) => item.value == _controller.craneNoDropdownID.value) ? _controller.craneNoDropdownID.value : null,
      onChanged: isDisable
          ? null
          : (newValue) {
              setState(() {
                _controller.craneNoDropdownID.value = newValue.toString();
                final selectedItem = _controller.craneNoList.firstWhere(
                  (item) => item.value == newValue,
                );
                _controller.craneNoDropdownText = selectedItem.text!;
              });
            },
      items: _controller.craneNoList.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text!, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _expEntryDtFun() {
    return GestureDetector(
      onTap: () async {
        CustomDatePicker.allDateEnable(context, _controller.expEntryDtController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.expEntryDtController,
        decoration: InputDecoration(
            labelText: 'Expense Entry Date',
            prefixIcon: const Icon(Icons.date_range),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.expEntryReqDtErrorText.isNotEmpty ? _controller.expEntryReqDtErrorText : null),
        style: TextStyle(
            color: _controller.expenseEntryId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  Widget _vendorCategoryDropdownFun() {
    if (_controller.vendorCategoryDropdownText.isNotEmpty &&
        !_controller.vendorCategoryListFinal.map((item) => item.text).contains(_controller.vendorCategoryDropdownText)) {
      _controller.vendorCategoryDropdownText = _controller.vendorCategoryListFinal.isNotEmpty ? _controller.vendorCategoryListFinal.first.text ?? '' : '';
    }

    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
          isDense: false,
          labelText: "Vendor Category",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.vendorCategoryDropdownErrorText.isNotEmpty ? _controller.vendorCategoryDropdownErrorText : null),
      hint: const Text('Selected Vendor Category', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.vendorCategoryListFinal.map((item) => item.text).contains(_controller.vendorCategoryDropdownText)
          ? _controller.vendorCategoryDropdownText
          : null,
      onChanged: (newValue) {
        setState(() {
          // final selectedItem = _controller.vendorCategoryListFinal.firstWhere(
          //   (item) => item.text == newValue,
          // );
          _controller.vendorCategoryDropdownText = newValue.toString();
        });
        _handleVendorCategory();
      },
      items: _controller.vendorCategoryListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.text,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _expEtyDetailGstNo() {
    return TextFormField(
      enabled: false,
      controller: _controller.gstNoController,
      maxLines: 1,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        LengthLimitingTextInputFormatter(500),
      ],
      decoration: InputDecoration(
        enabled: false,
        label: const Text(
          'GST No.',
          style: TextStyle(color: ColorConfig.gray),
        ),
        errorText: _controller.gstNoErrorText.value.isNotEmpty ? _controller.gstNoErrorText.value : null,
        hintText: 'GST No.',
        focusColor: Colors.grey,
        prefixIcon: const Icon(Icons.edit_note),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: _controller.borderColor),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
    );
  }

  Widget _expEntryDetailInvoiceNo() {
    return TextFormField(
      enabled: true,
      maxLines: null,
      controller: _controller.invoiceController,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        LengthLimitingTextInputFormatter(500),
      ],
      onChanged: (val) {
        setState(() {
          _handleInvoiceNo();
        });
      },
      decoration: InputDecoration(
        errorText: _controller.invoiceErrorText.isNotEmpty ? _controller.invoiceErrorText : null,
        labelText: 'Invoice No.',
        prefixIcon: const Padding(
            padding: EdgeInsets.all(12.0),
            child: ImageIcon(
              AssetImage('assets/icon/ic_invoice.png'),
              size: 24,
            )),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
    );
  }

  Widget _expEtyDetailBillOfCopy() {
    return Row(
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
            controller: _controller.docNameController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              suffixIcon: Visibility(
                visible: _controller.docNameController.text.isNotEmpty,
                child: IconButton(
                  onPressed: () {
                    setState(() {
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
              ),
              labelText: 'Bill Of Copy',
              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        InkWell(
          onTap: () {
            setState(() {
              yourFilePickerMethod();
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
              Icons.attach_file,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _expEntryDetailsExpAmount() {
    return TextFormField(
      enabled: true,
      maxLines: null,
      controller: _controller.expenseAmountController,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        LengthLimitingTextInputFormatter(500),
        FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*\.?[0-9]*$')),
      ],
      keyboardType: TextInputType.number,
      onChanged: (val) {
        setState(() {
          _handleExpenseAmount();
        });
      },
      decoration: InputDecoration(
        errorText: _controller.expenseAmountErrorText.isNotEmpty ? _controller.expenseAmountErrorText : null,
        labelText: 'Expense Amount',
        prefixIcon: const Padding(
            padding: EdgeInsets.all(12.0),
            child: ImageIcon(
              AssetImage('assets/icon/ic_amounts.png'),
              size: 24,
            )),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
    );
  }

  Widget _expEntryDetailsIgstAmount() {
    return Visibility(
        visible: _controller.isAppliedIgst.value,
        child: Column(
          children: [
            _expEntryDetailsSpace(),
            Row(children: [
              Expanded(
                  flex: 8,
                  child: TextFormField(
                    enabled: false,
                    maxLines: null,
                    controller: _controller.igstAmountController,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(500),
                    ],
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      setState(() {
                        _handleIGST();
                      });
                    },
                    decoration: InputDecoration(
                      errorText: _controller.igstAmountErrorText.isNotEmpty ? _controller.igstAmountErrorText : null,
                      labelText: 'IGST Amount',
                      labelStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: ImageIcon(
                            AssetImage('assets/icon/ic_gst.png'),
                            size: 24,
                          )),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                    ),
                  )),
              const SizedBox(
                width: 5,
              ),
              Expanded(
                  flex: 3,
                  child: TextFormField(
                    enabled: false,
                    controller: _controller.igstPercentController,
                    decoration: InputDecoration(
                      labelText: 'Percent',
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Icon(
                            Icons.percent,
                            size: 20,
                          )),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
                    ),
                  ))
            ]),
          ],
        ));
  }

  Widget _expEntryDetailsCgstAmount() {
    return Visibility(
        visible: _controller.isAppliedCgst.value,
        child: Column(
          children: [
            _expEntryDetailsSpace(),
            Row(children: [
              Expanded(
                flex: 8,
                child: TextFormField(
                  enabled: false,
                  maxLines: null,
                  controller: _controller.cgstAmountController,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(500),
                  ],
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    setState(() {
                      _handleCGST();
                    });
                  },
                  decoration: InputDecoration(
                    errorText: _controller.cgstAmountErrorText.isNotEmpty ? _controller.cgstAmountErrorText : null,
                    labelText: 'CGST Amount',
                    labelStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: ImageIcon(
                          AssetImage('assets/icon/ic_gst.png'),
                          size: 24,
                        )),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  ),
                ),
              ),
              const SizedBox(
                width: 5,
              ),
              Expanded(
                  flex: 3,
                  child: TextFormField(
                    enabled: false,
                    controller: _controller.cgstPercentController,
                    decoration: InputDecoration(
                      labelText: 'Percent',
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Icon(
                            Icons.percent,
                            size: 20,
                          )),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
                    ),
                  ))
            ]),
          ],
        ));
  }

  Widget _expEntryDetailsSgstAmount() {
    return Visibility(
        visible: _controller.isAppliedSgst.value,
        child: Column(
          children: [
            _expEntryDetailsSpace(),
            Row(children: [
              Expanded(
                  flex: 8,
                  child: TextFormField(
                    enabled: false,
                    maxLines: null,
                    controller: _controller.sgstAmountController,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(500),
                    ],
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      setState(() {
                        _handleSGST();
                      });
                    },
                    decoration: InputDecoration(
                      errorText: _controller.sgstAmountErrorText.isNotEmpty ? _controller.sgstAmountErrorText : null,
                      labelText: 'SGST Amount',
                      labelStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: ImageIcon(
                            AssetImage('assets/icon/ic_gst.png'),
                            size: 24,
                          )),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                    ),
                  )),
              const SizedBox(
                width: 5,
              ),
              Expanded(
                  flex: 3,
                  child: TextFormField(
                    enabled: false,
                    controller: _controller.sgstPercentController,
                    decoration: InputDecoration(
                      labelText: 'Percent',
                      prefixIcon: const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Icon(
                            Icons.percent,
                            size: 20,
                          )),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 10.0),
                    ),
                  ))
            ]),
          ],
        ));
  }

  Widget _expEntryDetailsNetAmount() {
    return TextFormField(
      enabled: false,
      maxLines: null,
      controller: _controller.netAmountController,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        LengthLimitingTextInputFormatter(500),
      ],
      keyboardType: TextInputType.number,
      onChanged: (val) {
        setState(() {
          // _handleNetAmount();
        });
      },
      decoration: InputDecoration(
        errorText: _controller.netAmountErrorText.isNotEmpty ? _controller.netAmountErrorText : null,
        labelText: 'Net Amount',
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: const Padding(
            padding: EdgeInsets.all(12.0),
            child: ImageIcon(
              AssetImage('assets/icon/ic_net_amount.png'),
              size: 24,
            )),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
    );
  }

  Widget _expEntryDetailsNotes() {
    return TextFormField(
      enabled: true,
      onChanged: (val) {
        setState(() {
          _handleNotes();
        });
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
    );
  }

  Widget _expEntryDetailsUpdateBtn() {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Expanded(
          flex: 1,
          child: AbsorbPointer(
              absorbing: false,
              child: ElevatedButton.icon(
                onPressed: () {
                  _scrollToWidget(_field1Key);
                  _expenseEntryDetailsValidation();
                },
                icon: Icon(Icons.add, color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white),
                label: Text('Add', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
                  shape: WidgetStateProperty.all<OutlinedBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
              ))),
      const SizedBox(width: 10),
      Expanded(
          flex: 1,
          child: Visibility(
            visible: isVisibleDetails(),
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
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                ),
                child: Text('Clear', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
              ),
            ),
          )),
    ]);
  }

  void _scrollToWidget(GlobalKey key) {
    final RenderBox renderBox = key.currentContext!.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero, ancestor: null).dy;

    _scrollController.animateTo(
      offset + _scrollController.offset - 100,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _expenseEntryDetailsValidation() async {
    if (isEditDetails.value) {
      remain = double.parse(editBalance.value);
    } else {
      remain = double.parse(_controller.remainAdvanceBal.value);
    }
    if (_controller.headNameDropdownID == null) {
      setState(() {
        var et = 'Please Select Expense Header Name !!';
        _controller.expHeadNameErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.vendorNameDropdownID == null) {
      setState(() {
        var et = 'Please Select Vendor Name !!';
        _controller.vendorNameDropdownErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.vendorCategoryDropdownText.isEmpty) {
      setState(() {
        var et = 'Please Select Vendor Category !!';
        _controller.vendorCategoryDropdownErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.invoiceController.text.isEmpty) {
      setState(() {
        var et = 'Please Enter Invoice Number !!';
        _controller.invoiceErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.expenseAmountController.text.isEmpty) {
      setState(() {
        var et = 'Please Enter Expense Amount !!';
        _controller.expenseAmountErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.igstAmountController.text.isEmpty && _controller.isAppliedIgst.value) {
      setState(() {
        var et = 'Please Enter Proper Expense Amount !!';
        _controller.igstAmountErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.cgstAmountController.text.isEmpty && _controller.isAppliedCgst.value) {
      setState(() {
        var et = 'Please Enter CGST !!';
        _controller.cgstAmountErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (_controller.sgstAmountController.text.isEmpty && _controller.isAppliedSgst.value) {
      setState(() {
        var et = 'Please Enter SGST !!';
        _controller.sgstAmountErrorText = et;
        _controller.borderColor = Colors.red;
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, et);
      });
    } else if (mainTotal > remain) {
      printData("main editBalance ", "$mainTotal  -> $editBalance ->> ${_controller.remainAdvanceBal.value}");
      setState(() {
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, "The remaining advance balance is insufficient to cover the expense amount.");
      });
    } else if (mainTotal > remain) {
      printData("main editBalance ", "$mainTotal  -> $editBalance ->> ${_controller.remainAdvanceBal.value}");
      setState(() {
        CustomSnackBarHelper.snackBarErrorMsgWithPosition(context, "The remaining advance balance is insufficient to cover the expense amount.");
      });
    } else {
      remain = remain - mainTotal;
      bool result = await _controller.expenseEntryDetailsSaveOrEditAPI();
      if (result) {
        setState(() {
          _handleClearField();
          _scrollToBottom();
        });
        // }
      }
    }
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _validationClubNew(bool isNewInsert) async {
    if (_controller.siteDropdownID == null || _controller.siteDropdownID == '') {
      setState(() {
        _controller.siteDropdownErrorText = 'Please Select Site From !!';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.craneNoDropdownID.isEmpty || _controller.craneNoDropdownID.value == '0') {
      setState(() {
        _controller.vehicleDropdownErrorText = 'Please Select Crane No !!';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.expEntryDtController.text.isEmpty) {
      setState(() {
        _controller.expEntryReqDtErrorText = 'Please Select Request Date !!';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
      });

      await _controller.insertFinalExpenseEntryAPICall();
      if (mounted) {
        if (!isNewInsert) {
          Navigator.of(
            context,
          ).pop(true);
        } else {
          _controller.fetchExpenseEntryById();
        }
        setState(() {
          _controller.isDisable = false;
        });
      }
      _isLoading = false;
    }
  }

  void _handleSiteName() {
    if (_controller.siteDropdownID == '') {
      setState(() {
        _controller.siteDropdownErrorText = 'Please Select Site Name !!';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.siteDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleVendorName() {
    if (_controller.vendorNameDropdownID == '') {
      _controller.vendorNameDropdownErrorText = 'Please Select Vendor Name !!';
      _controller.borderColor = Colors.red;
    } else {
      _controller.vendorNameDropdownErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleVendorCategory() {
    if (_controller.vendorCategoryDropdownText == '') {
      _controller.vendorCategoryDropdownErrorText = 'Please Select Vendor Category !!';
      _controller.borderColor = Colors.red;
    } else {
      _controller.vendorCategoryDropdownErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleHeadName() {
    if (_controller.headNameDropdownID == null) {
      _controller.expHeadNameErrorText = "Please Enter Head Name !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.expHeadNameErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleExpenseAmount() {
    var gstData = _controller.gstInfoList.value;
    var amtCtrl = _controller.expenseAmountController.text;
    var totalIgst = 0.0;
    var totalCgst = 0.0;
    var totalSgst = 0.0;
    if (amtCtrl.isEmpty) {
      _controller.expenseAmountErrorText = "Please Enter Amount !!";
      _controller.igstAmountController.text = '0.0';
      _controller.cgstAmountController.text = '0.0';
      _controller.sgstAmountController.text = '0.0';
      _controller.netAmountController.text = '0.0';
      _controller.borderColor = Colors.red;
    } else {
      if (_controller.isAppliedIgst.value) {
        totalIgst = (double.parse(amtCtrl) * double.parse(gstData.igst) / 100);
        _controller.igstAmountController.text = totalIgst.toString();
      }
      if (_controller.isAppliedCgst.value) {
        totalCgst = (double.parse(amtCtrl) * double.parse(gstData.cgst) / 100);
        _controller.cgstAmountController.text = totalCgst.toString();
      }
      if (_controller.isAppliedSgst.value) {
        totalSgst = (double.parse(amtCtrl) * double.parse(gstData.sgst) / 100);
        _controller.sgstAmountController.text = totalSgst.toString();
      }
      mainTotal = totalIgst + totalCgst + totalSgst + double.parse(amtCtrl);
      remain = double.parse(_controller.remainAdvanceBal.value);
      if (_controller.isAppliedIgst.value || _controller.isAppliedIgst.value || _controller.isAppliedIgst.value) {
        if (mainTotal > remain) {
          // if (mainTotal > double.parse(editBalance.value)) {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: "The remaining advance balance is insufficient to cover the expense amount.");
        }
      }
      _controller.netAmountController.text = mainTotal.toStringAsFixed(2);
      _controller.expenseAmountErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleIGST() {
    if (_controller.igstAmountController.text.isEmpty) {
      _controller.igstAmountErrorText = "Please Enter IGST Amount !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.igstAmountErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleCGST() {
    if (_controller.cgstAmountController.text.isEmpty) {
      _controller.cgstAmountErrorText = "Please Enter CGST Amount !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.cgstAmountErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleSGST() {
    if (_controller.sgstAmountController.text.isEmpty) {
      _controller.sgstAmountErrorText = "Please Enter SGST Amount !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.sgstAmountErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleNetAmount() {
    if (_controller.netAmountController.text.isEmpty) {
      _controller.netAmountErrorText = "Please Enter Net Amount !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.netAmountErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleInvoiceNo() {
    if (_controller.invoiceController.text.isEmpty) {
      _controller.invoiceErrorText = "Please Enter Invoice No. !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.invoiceErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleNotes() {
    if (_controller.expenseDetailsNotesController.text.isEmpty) {
      _controller.expNotesErrorText = "Please Enter Notes !!";
      _controller.borderColor = Colors.red;
    } else {
      _controller.expNotesErrorText = '';
      _controller.borderColor = Colors.black;
    }
  }

  void _handleClearField() {
    _controller.invoiceController.clear();
    _controller.expenseAmountController.clear();
    _controller.igstAmountController.clear();
    _controller.cgstAmountController.clear();
    _controller.sgstAmountController.clear();
    _controller.netAmountController.clear();
    _controller.gstNoController.clear();
    _controller.expenseDetailsNotesController.clear();
    _controller.headNameDropdownID = null;
    _controller.vendorNameDropdownID = null;
    _controller.docNameController.clear();
    _controller.docNameController.text = '';
    isEditDetails.value = false;
  }
}
