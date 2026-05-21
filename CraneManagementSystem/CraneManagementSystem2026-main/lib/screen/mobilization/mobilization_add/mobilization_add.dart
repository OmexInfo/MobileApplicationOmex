import 'package:file_picker/file_picker.dart';
import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/component/permission.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_time_format.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../widget/custom_list_row.dart';
import '../../../widget/custom_progress_dialog.dart';
import 'mobilization_add_controller.dart';

class MobilizationAddScreen extends StatefulWidget {
  const MobilizationAddScreen({super.key});

  @override
  State<MobilizationAddScreen> createState() => _MobilizationAddScreenState();
}

class _MobilizationAddScreenState extends State<MobilizationAddScreen> {
  final MobilizationAddController _controller =
      Get.put(MobilizationAddController(Get.arguments['MobilizationID'].toString(), Get.arguments['operation'].toString()));

  bool _isDisableBtn = false;
  bool disableDropdown = false;
  bool disableSiteDropdown = false;
  String operation = "";
  double labelFontSize = 13;
  double valueFontSize = 14;
  double sizeBoxHeight = 15;

  Future<String?> yourFilePickerMethod() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {});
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
    operation = Get.arguments['operation'].toString();
    if (Get.arguments['MobilizationID'].toString().isNotEmpty) {
      _controller.isReceived = "0";
    } else {
      _controller.mobilizationId = '0';
      _controller.mobilizationPrefix = "";
      _controller.mobilizationNo = "";
      _controller.receiveRemarks = "";
      _controller.isReceived = '0';

      _controller.siteFromDropdownID = PreferenceUtils.getLoginSiteId();
      _controller.siteFromDropdownText = PreferenceUtils.getLoginSiteName();

      _controller.startDtController.text = CustomDatePicker.currentDate();
      _controller.startTimeController.text = CustomTimePicker.currentTime24();
    }
  }

  @override
  void dispose() {
    _controller.startDtController.dispose();
    _controller.endDtController.dispose();
    _controller.startTimeController.dispose();
    _controller.endTimeController.dispose();
    _controller.notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Scaffold(
          appBar: const CustomAppBar(
            title: 'Mobilization',
          ),
          body: operation == 'view' ? Obx(() => _buildViewUi()) : _buildUI()),
      Obx(() {
        if (_controller.isLoading.value) {
          return const Center(
            child: CustomProgressDialog(),
          );
        } else {
          return const SizedBox.shrink();
        }
      }),
    ]);
  }

  Widget _buildViewUi() {
    var mobiItem = _controller.mobilizationData.value;

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomListRow(
              label: 'Mobilization No',
              value: (mobiItem.mobilizationPrefix.toString() + mobiItem.mobilizationNo.toString()),
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'Date',
              value: mobiItem.movementStartDate,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'User',
              value: mobiItem.userName,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            const CustomTitleText2(visible: true, text: "Mobilization Details"),
            CustomListRow(
              label: '${PreferenceUtils.getTitleName()} No',
              value: mobiItem.craneRegistrationNumber,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'From Site',
              value: mobiItem.mstrFromSiteName,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'To Site',
              value: mobiItem.mstrToSiteName,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(label: 'Movement Start Dt', value: mobiItem.movementStartDate, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Movement End Dt', value: mobiItem.movementEndDate, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Remarks', value: mobiItem.remarks, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            Visibility(
              visible: mobiItem.isReceived.toString().toLowerCase() == 'true' || mobiItem.isReceived == '1',
              child: CustomListRow(
                label: 'ReceiveRemarks',
                value: mobiItem.receiveRemarks,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
            ),
            Visibility(
              visible: mobiItem.isReceived.toString().toLowerCase() == 'true' || mobiItem.isReceived == '1',
              child: CustomListRow(
                label: 'Is Received',
                valueColor: Colors.red,
                value: mobiItem.isReceived.toString().toLowerCase() == 'false' || mobiItem.isReceived == '0' ? 'No' : 'Yes',
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize,
              ),
            ),
            Visibility(
              visible: mobiItem.deliveryChallanUpload != null && mobiItem.deliveryChallanUpload != '',
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Attachment',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 30,
                    child: IconButton(
                      highlightColor: Colors.transparent,
                      color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black,
                      icon: const Icon(Icons.attach_file),
                      onPressed: () {
                        launchUrl(Uri.parse(mobiItem.deliveryChallanUpload ?? ''));
                      },
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUI() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
        child: Column(
          children: [
            Obx(() => _siteFromDropdownFun()),
            SizedBox(height: sizeBoxHeight),
            Obx(() => _siteToDropdownFun()),
            Obx(() => _machineNoDropdownFun()),
            SizedBox(height: sizeBoxHeight),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Expanded(child: _startDtFun()), const SizedBox(width: 10), Expanded(child: _startTimeFun())],
            ),
            SizedBox(height: sizeBoxHeight),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Expanded(child: _endDtFun()), const SizedBox(width: 10), Expanded(child: _endTimeFun())],
            ),
            SizedBox(height: sizeBoxHeight),
            TextFormField(
              enabled: true,
              controller: _controller.notesController,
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
            SizedBox(height: sizeBoxHeight),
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
                    controller: _controller.docNameController,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      suffixIcon: Visibility(
                        visible: _controller.docNameController.text.isNotEmpty,
                        child: IconButton(
                          onPressed: () {
                            setState(() {
                              _controller.docNameController.text = '';
                              _controller.docNameController.clear();
                            });
                          },
                          icon: const Icon(Icons.close, color: ColorConfig.lightPrimaryColor),
                          tooltip: 'Pause',
                        ),
                      ),
                      labelText: 'Attachment Name',
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(
                  width: 5,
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
            ),
            SizedBox(height: sizeBoxHeight),
            CustomButton(
              buttonText: _controller.mobilizationId != "0" ? 'Update' : 'Submit',
              onPressed: () {
                _validationClubNew();
              },
              isLoading: false,
              isDisable: _isDisableBtn,
            )
          ],
        ),
      ),
    );
  }

  Widget _machineNoDropdownFun() {
    disableDropdown = _controller.craneNoListFinal.length <= 1;

    _controller.craneNoDropdownID = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.value : null;
    _controller.craneNoDropdownText = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.text : null;

    if (_controller.mobilizationId.isNotEmpty) {
      if (_controller.mobilizationId != '0') {
        _controller.craneNoDropdownID = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.value : '';
        disableDropdown = true;
      } else {}
    }

    return Visibility(
        visible: _controller.isCraneList.value,
        child: Column(children: [
          SizedBox(height: sizeBoxHeight),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              isDense: false,
              labelText: "${PreferenceUtils.getTitleName()} No",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide(color: _controller.borderColor),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            ),
            hint: Text('Selected ${PreferenceUtils.getTitleName()} No', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
            value: _controller.craneNoDropdownID ?? (_controller.craneNoListFinal.length <= 1 ? _controller.craneNoDropdownID : null),
            onChanged: disableDropdown
                ? null
                : (newValue) {
                    setState(() {
                      _controller.craneNoDropdownID = newValue!;
                      final selectedItem = _controller.craneNoListFinal.first;
                      if (selectedItem != null) {
                        _controller.craneNoDropdownText = selectedItem.text.toString();
                      }
                    });
                  },
            items: _controller.craneNoListFinal.map((data) {
              return DropdownMenuItem<String>(
                value: data.value,
                child: Text(data.text.toString(), style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
              );
            }).toList(),
          )
        ]));
  }

  Widget _siteFromDropdownFun() {
    disableSiteDropdown = _controller.siteFromListFinal.length <= 1;
    if (disableSiteDropdown) {
      _controller.siteFromDropdownID = _controller.siteFromListFinal.isNotEmpty ? _controller.siteFromListFinal.first.value : null;

      if (_controller.siteFromDropdownID != null) {
        _controller.siteFromDropdownText = (_controller.siteFromListFinal.isNotEmpty ? _controller.siteFromListFinal.first.text ?? '' : '');
      }
    }

    if (_controller.mobilizationId.isNotEmpty) {
      if (_controller.mobilizationId == '0') {
        if (disableSiteDropdown) {
        } else {
          disableSiteDropdown = false;
        }
      } else {
        _controller.siteFromDropdownID = _controller.siteFromListFinal.isNotEmpty ? _controller.siteFromListFinal.first.value : '';
        disableSiteDropdown = true;
      }
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "Site From",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.siteFromDropdownErrorText.isNotEmpty ? _controller.siteFromDropdownErrorText : null),
      hint: const Text('Selected Site From', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.siteFromDropdownID,
      onChanged: disableSiteDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.siteFromDropdownID = newValue!;
                _controller.fetchCraneNoDropdownAPICall();
                _handleSiteFrom();
                final selectedItem = _controller.siteFromListFinal.firstWhere((item) => item.value == newValue);
                _controller.siteFromDropdownText = selectedItem.text ?? '';
              });
            },
      items: _controller.siteFromListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _siteToDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "Site To",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.siteToDropdownErrorText.isNotEmpty ? _controller.siteToDropdownErrorText : null),
      hint: const Text('Selected Site To', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.siteToDropdownID,
      onChanged: (newValue) {
        setState(() {
          _controller.siteToDropdownID = newValue!;
          _handleSiteTo();
          final selectedItem = _controller.siteToListFinal.firstWhere(
            (item) => item['value'] == newValue,
            orElse: () => <String, dynamic>{},
          );
          if (selectedItem != null) {
            _controller.siteToDropdownText = selectedItem['Text'];
          }
        });
      },
      items: _controller.siteToListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text'], style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _startDtFun() {
    return GestureDetector(
      onTap: () async {
        CustomDatePicker.allDateEnable(context, _controller.startDtController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.startDtController,
        decoration: InputDecoration(
            labelText: 'Start Date',
            prefixIcon: const Icon(Icons.date_range),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.startDtErrorText.isNotEmpty ? _controller.startDtErrorText : null),
        style: TextStyle(
            color: _controller.mobilizationId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  Widget _startTimeFun() {
    return GestureDetector(
      onTap: () async {
        CustomTimePicker.allTimeEnable24(context, _controller.startTimeController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.startTimeController,
        decoration: InputDecoration(
            labelText: 'Start Time',
            prefixIcon: const Icon(
              Icons.timer_outlined,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.startTimeErrorText.isNotEmpty ? _controller.startTimeErrorText : null),
        style: TextStyle(
            color: _controller.mobilizationId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  Widget _endDtFun() {
    return GestureDetector(
      onTap: () async {
        CustomDatePicker.allDateEnable(context, _controller.endDtController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.endDtController,
        decoration: InputDecoration(
            labelText: 'End Date',
            prefixIcon: const Icon(Icons.date_range),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.endDtErrorText.isNotEmpty ? _controller.endDtErrorText : null),
        style: TextStyle(
            color: _controller.mobilizationId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  Widget _endTimeFun() {
    return GestureDetector(
      onTap: () async {
        CustomTimePicker.allTimeEnable24(context, _controller.endTimeController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.endTimeController,
        decoration: InputDecoration(
            labelText: 'End Time',
            prefixIcon: const Icon(
              Icons.timer_outlined,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            errorMaxLines: 2,
            errorText: _controller.endTimeErrorText.isNotEmpty ? _controller.endTimeErrorText : null),
        style: TextStyle(
            color: _controller.mobilizationId != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.black
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  void _validationClubNew() async {
    if (!_controller.isCraneList.value) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select crane");
    } else if (_controller.siteFromDropdownID == null) {
      setState(() {
        _controller.siteFromDropdownErrorText = 'Please select site from';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.siteToDropdownID == null) {
      setState(() {
        _controller.siteToDropdownErrorText = 'Please select site to';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.startDtController.text.isEmpty) {
      setState(() {
        _controller.startDtErrorText = 'Please select start date';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.startTimeController.text.isEmpty) {
      setState(() {
        _controller.startTimeErrorText = 'Please select start time';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isDisableBtn = true;
      });

      String endDtTime = "";
      if (Get.arguments['MovementEndDate'].toString().isNotEmpty) {
        endDtTime = "${_controller.endDtController.text} ${_controller.endTimeController.text}";
      } else {
        if (_controller.endDtController.text.isNotEmpty && _controller.endTimeController.text.isNotEmpty) {
          endDtTime = "${_controller.endDtController.text} ${_controller.endTimeController.text}";
        } else if (_controller.endDtController.text.isNotEmpty) {
          endDtTime = _controller.endDtController.text;
        } else if (_controller.endTimeController.text.isNotEmpty) {
          endDtTime = _controller.endTimeController.text;
        }
      }
      try {
        await _controller.insertFinalMobilizationAPICall(context, endDtTime);
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _isDisableBtn = false;
            });
          }
        });
      } catch (e) {
        printData("error", e);
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      }
    }
  }

  void _handleSiteFrom() {
    if (_controller.siteFromDropdownID == null) {
      setState(() {
        _controller.siteFromDropdownErrorText = 'Please select site from';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.siteFromDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleSiteTo() {
    if (_controller.siteToDropdownID == null) {
      setState(() {
        _controller.siteToDropdownErrorText = 'Please select site to';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.siteToDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }
}
