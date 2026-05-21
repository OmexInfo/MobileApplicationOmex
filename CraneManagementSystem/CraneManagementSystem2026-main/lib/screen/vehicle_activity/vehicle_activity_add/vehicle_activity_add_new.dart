import 'package:fleet_management/component/font_size.dart';
import 'package:fleet_management/model/crane_activity_list_model.dart';
import 'package:fleet_management/screen/vehicle_activity/vehicle_activity_add/vehicle_activity_add_controller.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../component/color_config.dart';
import '../../../utils/app_utils.dart';
import '../../../widget/custom_list_row.dart';
import '../../../widget/custom_time_format.dart';
import '../../../widget/custom_title_text2.dart';

class VehicleActivityAddScreen extends StatefulWidget {
  const VehicleActivityAddScreen({super.key});

  @override
  State<VehicleActivityAddScreen> createState() => _VehicleActivityAddScreenState();
}

class _VehicleActivityAddScreenState extends State<VehicleActivityAddScreen> {
  final VehicleActivityAddController _controller = Get.put(VehicleActivityAddController(Get.arguments['VehicleActivityID'].toString()));

  bool _isLoading = false;
  bool _isDisable = false;
  bool disableDropdown = false;
  String operation = "";
  double labelFontSize = 13;
  double valueFontSize = 14;

  @override
  void initState() {
    super.initState();
    operation = Get.arguments['operation'].toString();

    if (Get.arguments['VehicleActivityID'].toString().isNotEmpty) {
      _controller.vehicleNoDropdownID = Get.arguments?['VehicleID'] ?? '';
      _controller.vehicleNoDropdownText = Get.arguments?['VehicleNo'] ?? '';
    } else {
      _controller.vehicleActivityID = '0';
      _controller.dtController.text = CustomDatePicker.currentDate();
      _controller.timeController.text = CustomTimePicker.currentTime24();
    }
  }

  @override
  void dispose() {
    _controller.vehicleController.dispose();
    _controller.dtController.dispose();
    _controller.timeController.dispose();
    _controller.currentUpperHmrController.dispose();
    _controller.currentUpperKmrController.dispose();
    _controller.opcController.dispose();
    _controller.remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBar(
          title: '${PreferenceUtils.getTitleName()} Activity',
        ),
        body: operation == 'view' ? Obx(() => _buildViewUi()) : _buildUI());
  }

  Widget _buildViewUi() {
    var item = _controller.craneActivityById.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomListRow(
              label: '${PreferenceUtils.getTitleName()} Activity No',
              value: (item.craneActivityPrefix.toString() + item.craneActivityNo.toString()),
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
              label: 'Date',
              value: item.activityDate,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'Crane No',
              value: item.craneRegistrationNumber,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'Remarks',
              value: item.remarks,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            const CustomTitleText2(visible: true, text: "Primary Engine Details"),
            CustomListRow(
              label: 'HMR',
              value: item.primaryEngineCurrentHMR,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            CustomListRow(
              label: 'KMR',
              value: item.primaryEngineCurrentKMR,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
            viewSecondaryEngine(item),
          ],
        ),
      ),
    );
  }

  Widget viewSecondaryEngine(CraneActivityListModel item) {
    return Visibility(
        visible: _controller.isSecondaryEngine.value,
        child: Column(
          children: [
            Divider(
              thickness: 1,
              color: Theme.of(context).primaryColor,
            ),
            Text(
              'Secondary Engine Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            Divider(
              thickness: 1,
              color: Theme.of(context).primaryColor,
            ),
            CustomListRow(
              label: 'HMR',
              value: item.secondaryEngineCurrentHMR,
              labelFontSize: labelFontSize,
              valueFontSize: valueFontSize,
            ),
          ],
        ));
  }

  Widget _buildUI() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => _machineNoDropdownFun()),
            const SizedBox(height: 23),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Expanded(child: _dtFun()), const SizedBox(width: 10), Expanded(child: _timeFun())],
            ),
            const SizedBox(height: 23),
            TextFormField(
              enabled: true,
              controller: _controller.remarksController,
              maxLines: null,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(255),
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
            Obx(() => widgetPrimaryEngine()),
            Obx(() => widgetSecondaryEngine()),
            const SizedBox(height: 23),
            CustomButton(
              buttonText: _controller.vehicleActivityID != "0" ? 'Update' : 'Submit',
              onPressed: () {
                _validationClub();
              },
              isLoading: _isLoading,
              isDisable: _isDisable,
            )
          ],
        ),
      ),
    );
  }

  Widget _machineNoDropdownFun() {
    // Determine if the dropdown should be disabled
    disableDropdown = _controller.vehicleNoListFinal.length <= 1;

    // Get the default value (first item in the list)
    if (disableDropdown) {
      _controller.vehicleNoDropdownID = _controller.vehicleNoListFinal.isNotEmpty ? _controller.vehicleNoListFinal.first['value'] : null;

      if (_controller.vehicleNoDropdownID != null) {
        _controller.vehicleNoDropdownText = _controller.vehicleNoListFinal.isNotEmpty ? _controller.vehicleNoListFinal.first['Text'] : null;

        _controller.fetchDataByMachineId(_controller.vehicleNoDropdownID.toString());
      }
    }

    if (_controller.vehicleActivityID.isNotEmpty) {
      if (_controller.vehicleActivityID == '0') {
        if (disableDropdown) {
        } else {
          disableDropdown = false;
        }
      } else {
        _controller.vehicleNoDropdownID = _controller.vehicleNoListFinal
            .firstWhere((item) => item['Text'] == _controller.vehicleNoDropdownText, orElse: () => <String, dynamic>{})['value'];

        disableDropdown = true;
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
          errorText: _controller.vehicleNoDropdownErrorText.isNotEmpty ? _controller.vehicleNoDropdownErrorText : null),
      hint: Text('Selected ${PreferenceUtils.getTitleName()} No', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.vehicleNoDropdownID ?? (_controller.vehicleNoListFinal.length <= 1 ? _controller.vehicleNoDropdownID : null),
      onChanged: disableDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.vehicleNoDropdownID = newValue!;
                _handleVehicleNo();
                final selectedItem = _controller.vehicleNoListFinal.firstWhere(
                  (item) => item['value'] == newValue,
                  orElse: () => <String, dynamic>{},
                );

                // Print the selected item's text
                if (selectedItem != null) {
                  _controller.vehicleNoDropdownText = selectedItem['Text'];

                  _controller.fetchDataByMachineId(_controller.vehicleNoDropdownID.toString());
                }
              });
            },
      items: _controller.vehicleNoListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text'], style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _dtFun() {
    return GestureDetector(
      onTap: () {
        if (_controller.vehicleActivityID != "0") {
        } else {
          CustomDatePicker.futureDateDisable(context, _controller.dtController);
        }
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.dtController,
        decoration: InputDecoration(
          labelText: 'Date',
          prefixIcon: const Icon(Icons.date_range),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        ),
        style: TextStyle(
            color: _controller.vehicleActivityID != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.grey
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  Widget _timeFun() {
    return GestureDetector(
      onTap: () async {
        if (_controller.vehicleActivityID != "0") {
        } else {
          CustomTimePicker.allTimeEnable24(context, _controller.timeController);
        }
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.timeController,
        decoration: InputDecoration(
          labelText: 'Time',
          prefixIcon: const Icon(Icons.timer_outlined),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        ),
        style: TextStyle(
            color: _controller.vehicleActivityID != "0"
                ? PreferenceUtils.getIsTheme()
                    ? getColorWithOpacity(Colors.white, 0.6)
                    : Colors.grey
                : PreferenceUtils.getIsTheme()
                    ? Colors.white
                    : Colors.black),
      ),
    );
  }

  void _validationClub() async {
    if (_controller.vehicleNoDropdownID == null) {
      setState(() {
        _controller.vehicleNoDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.currentUpperHmrController.text.isEmpty) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Please enter Upper Current HMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperHmrController.text) <= 0) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Upper Current HMR must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperHmrValueNotifier.value) > double.parse(_controller.currentUpperHmrController.text)) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Upper Current HMR must be greater than Upper Previous HMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.currentUpperKmrController.text.isEmpty) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Please enter Upper Current KMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperKmrController.text) <= 0) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Upper Current KMR  must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperKmrValueNotifier.value) > double.parse(_controller.currentUpperKmrController.text)) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Upper Current KMR  must be greater than Upper Previous KMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && _controller.currentAuxiliaryHmrController.text.isEmpty) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Please enter Auxiliary Current HMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && double.parse(_controller.currentAuxiliaryHmrController.text) <= 0) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Auxiliary Current HMR must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value &&
        double.parse(_controller.currentAuxiliaryHmrValueNotifier.value) > double.parse(_controller.currentAuxiliaryHmrController.text)) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Auxiliary Current HMR must be greater than Auxiliary Previous HMR ';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      try {
        var item1 = _controller.craneActivityById.value;

        await _controller.insertFinalMachineActivityAPICall(
            context,
            _controller.vehicleNoDropdownID.toString(),
            _controller.remarksController.text,
            _controller.currentUpperHmrController.text,
            _controller.currentUpperKmrController.text,
            _controller.currentAuxiliaryHmrController.text,
            item1.craneActivityNo ?? '',
            item1.craneActivityPrefix ?? '');

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // Check if the widget is still mounted before calling setState
            setState(() {
              _isDisable = false;
            });
          }
        });
        _isLoading = false;
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
        _isLoading = false;
      }
    }
  }

  void _handleVehicleNo() {
    if (_controller.vehicleNoDropdownID == null) {
      setState(() {
        _controller.vehicleNoDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.vehicleNoDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleHMRLastReading() {
    if (_controller.currentUpperHmrController.text.isEmpty) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Please enter Upper Current HMR';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperHmrController.text) <= 0) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Upper Current HMR must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperHmrValueNotifier.value) > double.parse(_controller.currentUpperHmrController.text)) {
      setState(() {
        _controller.currentUpperHmrErrorText = 'Upper Current HMR must be greater than Upper Previous HMR';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.currentUpperHmrErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleKMRLastReading() {
    if (_controller.currentUpperKmrController.text.isEmpty) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Please enter Upper Current KMR';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperKmrController.text) <= 0) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Upper Current KMR must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentUpperKmrValueNotifier.value) > double.parse(_controller.currentUpperKmrController.text)) {
      setState(() {
        _controller.currentUpperKmrErrorText = 'Upper Current KMR must be greater than Upper Previous KMR';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.currentUpperKmrErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleSecondaryCurrentHMRLastReading() {
    if (_controller.currentAuxiliaryHmrController.text.isEmpty) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Please enter Auxiliary Current HMR ';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentAuxiliaryHmrController.text) <= 0) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Auxiliary Current HMR  must be greater than 0';
        _controller.borderColor = Colors.red;
      });
    } else if (double.parse(_controller.currentAuxiliaryHmrValueNotifier.value) > double.parse(_controller.currentAuxiliaryHmrController.text)) {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = 'Auxiliary Current HMR  must be greater than Auxiliary Previous HMR ';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.currentAuxiliaryHmrErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  Widget widgetPrimaryEngine() {
    return Visibility(
        visible: _controller.isPrimaryEngine.value,
        child: Column(
          children: [
            const SizedBox(height: 23),
            const Text(
              'Primary Engine',
              textAlign: TextAlign.start,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 15),
            TextFormField(
              enabled: true,
              onChanged: (value) {
                setState(() {
                  _handleHMRLastReading();
                });
              },
              controller: _controller.currentUpperHmrController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Current HMR',
                      style: const TextStyle(color: Colors.black, fontSize: 16), // Default style
                      children: [
                        TextSpan(
                            text: ' (Previous: ${_controller.previousUpperHmrController.text})',
                            style: const TextStyle(color: ColorConfig.lightPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ),
                  prefixIcon: const Icon(Icons.social_distance),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  errorMaxLines: 2,
                  errorStyle: const TextStyle(fontSize: FontSize.error),
                  errorText: _controller.currentUpperHmrErrorText.isNotEmpty ? _controller.currentUpperHmrErrorText : null),
              style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 15),
            TextFormField(
              enabled: true,
              controller: _controller.currentUpperKmrController,
              onChanged: (val) {
                _handleKMRLastReading();
              },
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Current KMR',
                      style: const TextStyle(color: Colors.black, fontSize: 16), // Default style
                      children: [
                        TextSpan(
                            text: ' (Previous: ${_controller.previousUpperKmrController.text})',
                            style: const TextStyle(color: ColorConfig.lightPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ),
                  prefixIcon: const Icon(Icons.social_distance),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  errorMaxLines: 2,
                  errorStyle: const TextStyle(fontSize: FontSize.error),
                  errorText: _controller.currentUpperKmrErrorText.isNotEmpty ? _controller.currentUpperKmrErrorText : null),
              style: const TextStyle(color: Colors.black),
            ),
          ],
        ));
  }

  Widget widgetSecondaryEngine() {
    return Visibility(
        visible: _controller.isSecondaryEngine.value,
        child: Column(children: [
          const SizedBox(height: 23),
          const Text(
            'Secondary Engine',
            textAlign: TextAlign.start,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 23),
          TextFormField(
            enabled: true,
            onChanged: (val) {
              _handleSecondaryCurrentHMRLastReading();
            },
            controller: _controller.currentAuxiliaryHmrController,
            textInputAction: TextInputAction.next,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: InputDecoration(
                label: RichText(
                  text: TextSpan(
                    text: 'Current HMR',
                    style: const TextStyle(color: Colors.black, fontSize: 16), // Default style
                    children: [
                      TextSpan(
                          text: ' (Previous: ${_controller.previousAuxiliaryHmrController.text})',
                          style: const TextStyle(color: ColorConfig.lightPrimaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ),
                prefixIcon: const Icon(Icons.social_distance),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                errorMaxLines: 2,
                errorStyle: const TextStyle(fontSize: FontSize.error),
                errorText: _controller.currentAuxiliaryHmrErrorText.isNotEmpty ? _controller.currentAuxiliaryHmrErrorText : null),
            style: const TextStyle(color: Colors.black),
          ),
        ]));
  }
}
