import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/model/common_dropdown_model.dart';
import 'package:fleet_management/model/consumption_list_model.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../component/font_size.dart';
import '../../../widget/custom_list_row.dart';
import '../../../widget/custom_time_format.dart';
import 'consumption_add_controller.dart';

class ConsumptionAddScreen extends StatefulWidget {
  const ConsumptionAddScreen({super.key});

  @override
  State<ConsumptionAddScreen> createState() => _ConsumptionAddScreenState();
}

class _ConsumptionAddScreenState extends State<ConsumptionAddScreen> {
  final ConsumptionAddController _controller =
      Get.put(ConsumptionAddController(Get.arguments['ConsumptionID'].toString(), Get.arguments['operation'].toString()));

  bool _isLoading = false;
  bool _isDisable = false;
  bool craneNoDisableDropdown = false;
  String operation = "";
  double labelFontSize = 13;
  double valueFontSize = 14;
  double spaceBW = 15;

  @override
  void initState() {
    super.initState();
    operation = Get.arguments['operation']?.toString() ?? '';
    _controller.radioBtnNotifier = ValueNotifier<String>("OWN");

    if (Get.arguments['ConsumptionID'].toString().isNotEmpty) {
      _controller.consumptionPrefix = Get.arguments?['ConsumptionPrefix'] ?? '';
    } else {
      _controller.consumptionId = '0';
      _controller.consumptionPrefix = '';
      _controller.consumptionNo = '';
      _controller.dtController.text = CustomDatePicker.currentDate();
      _controller.timeController.text = CustomTimePicker.currentTime24();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(appBar: const CustomAppBar(title: 'Consumption'), body: operation == 'view' ? Obx(() => _buildViewUi()) : _buildUI()),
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

  @override
  void dispose() {
    _controller.dtController.dispose();
    _controller.timeController.dispose();
    _controller.remarksController.dispose();

    //Primary Engine Field
    _controller.previousPrimaryHmrController.dispose();
    _controller.previousPrimaryKmrController.dispose();
    _controller.currentPrimaryHmrController.dispose();
    _controller.currentPrimaryKmrController.dispose();
    _controller.primaryQtyController.dispose();
    _controller.primaryRateController.dispose();
    _controller.primaryAmountController.dispose();

    //Secondary Engine Field
    _controller.previousSecondaryHmrController.dispose();
    _controller.currentSecondaryHmrController.dispose();
    _controller.secondaryQtyController.dispose();
    _controller.secondaryRateController.dispose();
    _controller.secondaryAmountController.dispose();
    super.dispose();
  }

  Widget _buildViewUi() {
    var item = _controller.consumptionDataById.value;

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomListRow(
                label: 'Consumption No',
                value: item.consumptionPrefix.toString() + item.consumptionNo.toString(),
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(label: 'Site Name', value: item.mstrSiteName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Crane No', value: item.craneRegistrationNumber, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Consumption Type', value: item.consumptionName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Feed In Time', value: item.dateOfConsumption, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Feed In Type', value: item.feedInType, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Remarks', value: item.remarks, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            viewPrimaryEngine(item),
            viewSecondaryEngine(item)
          ],
        ),
      ),
    );
  }

  Widget viewPrimaryEngine(ConsumptionData item) {
    return Visibility(
        visible: true,
        child: Column(
          children: [
            const CustomTitleText2(visible: true, text: "Primary Engine Details"),
            CustomListRow(label: 'HMR', value: item.primaryEngineCurrentHMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'KMR', value: item.primaryEngineCurrentKMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'UOM', value: item.primaryEngineUOMName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Quantity', value: item.primaryEngineQty, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Rate', value: item.primaryEngineRate, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Amount', value: item.primaryEngineAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize)
          ],
        ));
  }

  Widget viewSecondaryEngine(ConsumptionData item) {
    return Visibility(
        visible: item.isSecondaryEngine == '1',
        child: Column(
          children: [
            const CustomTitleText2(visible: true, text: "Secondary Engine Details"),
            CustomListRow(label: 'HMR', value: item.secondaryEngineCurrentHMR, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'UOM', value: item.secondaryEngineUOMName, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Quantity', value: item.secondaryEngineQty, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Rate', value: item.secondaryEngineRate, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Amount', value: item.secondaryEngineAmount, labelFontSize: labelFontSize, valueFontSize: valueFontSize)
          ],
        ));
  }

  Widget _buildUI() {
    return SingleChildScrollView(
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Obx(() => _machineNoDropdownFun()),
            SizedBox(height: spaceBW),
            Obx(() => _itemTypeOfConsumption()),
            SizedBox(height: spaceBW),
            _itemFeedInType(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Expanded(child: _dtFun()), const SizedBox(width: 10), Expanded(child: _timeFun())],
            ),
            SizedBox(height: spaceBW),
            TextFormField(
              enabled: true,
              controller: _controller.remarksController,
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
            SizedBox(height: spaceBW),
            Obx(() => _itemPrimaryEngine()),
            Obx(() => _itemSecondaryEngine()),
            CustomButton(
              buttonText: _controller.consumptionId != "0" ? 'Update' : 'Submit',
              onPressed: () {
                _validationClub();
              },
              isLoading: _isLoading,
              isDisable: _isDisable,
            )
          ])),
    );
  }

  Widget _itemSecondaryEngine() {
    return Visibility(
        visible: _controller.isSecondaryEngine.value,
        child: Column(
          children: [
            const CustomTitleText2(visible: true, text: "Secondary Engine"),
            const SizedBox(height: 10),
            TextFormField(
              enabled: true,
              onChanged: (value) {
                setState(() {
                  _handleSecondaryCurrentHMRLastReading();
                });
              },
              controller: _controller.currentSecondaryHmrController,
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
                            text: ' (Previous: ${_controller.previousSecondaryHmrController.text})',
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
                  errorText: _controller.currentSecondaryHmrErrorText.isNotEmpty ? _controller.currentSecondaryHmrErrorText : null),
              style: const TextStyle(color: Colors.black),
            ),
            SizedBox(height: spaceBW),
            _uomSecondaryDropdownFun(),
            SizedBox(height: spaceBW),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    enabled: true,
                    controller: _controller.secondaryQtyController,
                    onChanged: (val) {
                      _handleSecondaryLiter();
                      updateSecondaryTotal();
                    },
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: InputDecoration(
                        labelText: 'Qty',
                        prefixIcon: const Icon(Icons.oil_barrel),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.secondaryQtyErrorText.value.isNotEmpty ? _controller.secondaryQtyErrorText.value : null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    enabled: true,
                    controller: _controller.secondaryRateController,
                    onChanged: (val) {
                      updateSecondaryTotal();
                    },
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: InputDecoration(
                        labelText: 'Rate',
                        prefixIcon: const Icon(Icons.rate_review),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.secondaryRateErrorText.value.isNotEmpty ? _controller.secondaryRateErrorText.value : null),
                  ),
                ),
              ],
            ),
            SizedBox(height: spaceBW),
            TextFormField(
              enabled: false,
              controller: _controller.secondaryAmountController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixIcon: const Icon(Icons.currency_rupee),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
            SizedBox(height: spaceBW),
          ],
        ));
  }

  Widget _itemPrimaryEngine() {
    return Visibility(
        visible: _controller.isPrimaryEngine.value,
        child: Column(
          children: [
            const CustomTitleText2(visible: true, text: "Primary Engine"),
            const SizedBox(height: 10),
            TextFormField(
              enabled: true,
              onChanged: (value) {
                setState(() {
                  _handleHMRLastReading();
                });
              },
              controller: _controller.currentPrimaryHmrController,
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
                            text: ' (Previous: ${_controller.previousPrimaryHmrController.text})',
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
                  errorText: _controller.currentPrimaryHmrErrorText.isNotEmpty ? _controller.currentPrimaryHmrErrorText : null),
              style: const TextStyle(color: Colors.black),
            ),
            SizedBox(height: spaceBW),
            TextFormField(
              enabled: true,
              controller: _controller.currentPrimaryKmrController,
              onChanged: (val) {
                setState(() {
                  _handleKMRLastReading();
                });
              },
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: InputDecoration(
                  label: RichText(
                    text: TextSpan(
                      text: 'Current KMR',
                      style: const TextStyle(color: Colors.black, fontSize: 16), // Default style
                      children: [
                        TextSpan(
                            text: ' (Previous: ${_controller.previousPrimaryKmrController.text})',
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
                  errorText: _controller.currentPrimaryKmrErrorText.isNotEmpty ? _controller.currentPrimaryKmrErrorText : null),
              style: const TextStyle(color: Colors.black),
            ),
            SizedBox(height: spaceBW),
            Obx(() => _uomPrimaryDropdownFun()),
            SizedBox(height: spaceBW),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    enabled: true,
                    controller: _controller.primaryQtyController,
                    onChanged: (val) {
                      _handlePrimaryLiter();
                      updatePrimaryTotal();
                    },
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: InputDecoration(
                        labelText: 'Qty',
                        prefixIcon: const Icon(Icons.oil_barrel),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.primaryQtyErrorText.isNotEmpty ? _controller.primaryQtyErrorText : null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    enabled: true,
                    controller: _controller.primaryRateController,
                    onChanged: (val) {
                      updatePrimaryTotal();
                    },
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: InputDecoration(
                        labelText: 'Rate',
                        prefixIcon: const Icon(Icons.rate_review),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.primaryRateErrorText.isNotEmpty ? _controller.primaryRateErrorText : null),
                  ),
                ),
              ],
            ),
            SizedBox(height: spaceBW),
            TextFormField(
              enabled: false,
              controller: _controller.primaryAmountController,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                labelText: 'Amount',
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.currency_rupee),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
            SizedBox(height: spaceBW),
          ],
        ));
  }

  Widget _itemTypeOfConsumption() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _controller.selectedConsumptionTypeValue.value?.value,
      decoration: InputDecoration(
        isDense: false,
        labelText: "Consumption Type",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        errorMaxLines: 2,
        errorText: null,
      ),
      hint: const Text(
        'Select Consumption Type',
        style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal),
      ),
      items: _controller.dropdownConsumptionTypeItems.map((CommonDropdownData item) {
        return DropdownMenuItem<String>(
          value: item.value,
          child: Text(item.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _controller.selectedConsumptionTypeValue.value = _controller.dropdownConsumptionTypeItems.firstWhere(
            (item) => item.value == value,
            orElse: () => CommonDropdownData(),
          );
        }
      },
    );
  }

  Widget _itemFeedInType() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const Text(
          'Feed In Type',
          textAlign: TextAlign.start,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        _radioButtonWidget(),
      ],
    );
  }

  Widget _radioButtonWidget() {
    return ValueListenableBuilder<String>(
      valueListenable: _controller.radioBtnNotifier,
      builder: (context, value, child) {
        return Row(
          children: [
            Expanded(
              child: RadioListTile(
                  title: const Text("CLIENT"),
                  value: "CLIENT",
                  groupValue: value,
                  onChanged: (newValue) {
                    _controller.radioBtnNotifier.value = newValue!;
                  }),
            ),
            Expanded(
              child: RadioListTile(
                  title: const Text("OWN"),
                  value: "OWN",
                  groupValue: value,
                  onChanged: (newValue) {
                    _controller.radioBtnNotifier.value = newValue!;
                  }),
            ),
          ],
        );
      },
    );
  }

  Widget _machineNoDropdownFun() {
    craneNoDisableDropdown = _controller.craneNoListFinal.length <= 1;
    craneNoDisableDropdown = false;
    if (_controller.consumptionId == '0' && craneNoDisableDropdown) {
      _controller.craneNoDropdownID.value = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.value.toString() : '';

      _controller.craneNoDropdownText = _controller.craneNoListFinal.isNotEmpty ? _controller.craneNoListFinal.first.text : null;

      if (_controller.craneNoListFinal.isNotEmpty) {
        _controller.fetchDataByMachineId();
      }
    } else if (_controller.consumptionId != '0' && _controller.consumptionId.isNotEmpty && _controller.craneNoListFinal.isNotEmpty) {
      _controller.craneNoDropdownID.value =
          _controller.craneNoListFinal.firstWhere((item) => item.value.toString() == _controller.craneNoDropdownID.value).value.toString();
    }

    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
          isDense: false,
          labelText: "${PreferenceUtils.getTitleName()} No",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.craneNoDropdownErrorText.value.isNotEmpty ? _controller.craneNoDropdownErrorText.value : null),
      hint: const Text('Selected Crane No', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.craneNoListFinal.any((item) => item.value == _controller.craneNoDropdownID.value) ? _controller.craneNoDropdownID.value : null,
      onChanged: craneNoDisableDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.craneNoDropdownID.value = newValue!;

                final selectedItem = _controller.craneNoListFinal.firstWhere((item) => item.value == newValue);
                _controller.craneNoDropdownText = selectedItem.text;
                _controller.primaryQtyController.text = '';
                _controller.primaryAmountController.text = '';
                _controller.currentPrimaryHmrController.text = '';
                _controller.currentPrimaryKmrController.text = '';
                _handleCraneNo();
              });
              _controller.fetchDataByMachineId();
            },
      items: _controller.craneNoListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text ?? '', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _uomPrimaryDropdownFun() {
    return DropdownButtonFormField<String>(
      value: _controller.primarySelectedUOMValue.value?.value,
      isExpanded: true,
      decoration: InputDecoration(
          isDense: false,
          labelText: "UOM",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor.value)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.primaryUOMErrorText.value.isNotEmpty ? _controller.primaryUOMErrorText.value : null),
      hint: const Text('Select Primary UOM', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      items: _controller.primaryUOMItemList.map((CommonDropdownData item) {
        return DropdownMenuItem<String>(
          value: item.value,
          child: Text(item.text ?? ''),
        );
      }).toList(),
      onChanged: (value) {
        _controller.updatePrimarySelectedValue(
          _controller.primaryUOMItemList.firstWhere((item) => item.value == value),
        );
      },
    );
  }

  Widget _uomSecondaryDropdownFun() {
    return DropdownButtonFormField<String>(
      value: _controller.secondarySelectedUOMValue.value?.value,
      isExpanded: true,
      decoration: InputDecoration(
          isDense: false,
          labelText: "UOM",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor.value),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.secondaryUOMErrorText.isNotEmpty ? _controller.secondaryUOMErrorText : null),
      hint: const Text('Select Secondary UOM', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      items: _controller.secondaryUOMItemList.map((CommonDropdownData item) {
        return DropdownMenuItem<String>(value: item.value, child: Text(item.text ?? ''));
      }).toList(),
      onChanged: (value) {
        _controller.updateSecondarySelectedValue(_controller.secondaryUOMItemList.firstWhere((item) => item.value == value));
      },
    );
  }

  Widget _dtFun() {
    return GestureDetector(
        onTap: () async {
          if (_controller.consumptionId == "0") {
            CustomDatePicker.futureDateDisable(context, _controller.dtController);
          }
        },
        child: TextFormField(
            enabled: false,
            controller: _controller.dtController,
            decoration: InputDecoration(
                labelText: 'Date',
                prefixIcon: const Icon(Icons.date_range),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0)),
            style: TextStyle(
                color: _controller.consumptionId != "0"
                    ? PreferenceUtils.getIsTheme()
                        ? getColorWithOpacity(Colors.white, 0.6)
                        : Colors.grey
                    : PreferenceUtils.getIsTheme()
                        ? Colors.white
                        : Colors.black)));
  }

  Widget _timeFun() {
    return GestureDetector(
        onTap: () async {
          if (_controller.consumptionId != "0") {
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
              contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0)),
          style: TextStyle(
              color: _controller.consumptionId != "0"
                  ? PreferenceUtils.getIsTheme()
                      ? getColorWithOpacity(Colors.white, 0.6)
                      : Colors.grey
                  : PreferenceUtils.getIsTheme()
                      ? Colors.white
                      : Colors.black),
        ));
  }

  void updatePrimaryTotal() {
    try {
      setState(() {
        double requestQty = double.tryParse(_controller.primaryQtyController.text) ?? 0;
        double rate = double.tryParse(_controller.primaryRateController.text) ?? 0;
        double total = requestQty * rate;
        _controller.primaryAmountController.text = total.toStringAsFixed(2).toString();
      });
    } catch (e) {
      if (kDebugMode) {
        printData("Error", e);
      }
    }
  }

  void updateSecondaryTotal() {
    try {
      setState(() {
        double requestQty = double.tryParse(_controller.secondaryQtyController.text) ?? 0;
        double rate = double.tryParse(_controller.secondaryRateController.text) ?? 0;
        double total = requestQty * rate;
        _controller.secondaryAmountController.text = total.toStringAsFixed(2).toString();
      });
    } catch (e) {
      if (kDebugMode) {
        printData("Error", e);
      }
    }
  }

  void _validationClub() async {
    if (_controller.craneNoDropdownID.value.isEmpty) {
      _controller.craneNoDropdownErrorText.value = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
      _controller.borderColor.value = Colors.red;
    } else if (_controller.currentPrimaryHmrController.text.isEmpty) {
      setState(() {
        _controller.currentPrimaryHmrErrorText = 'Please enter Primary Current HMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.currentPrimaryHmrController.text) <= 0) {
      setState(() {
        _controller.currentPrimaryHmrErrorText = 'Primary Current HMR must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.currentPrimaryHmrValueNotifier.value) > double.parse(_controller.currentPrimaryHmrController.text)) {
      setState(() {
        _controller.currentPrimaryHmrErrorText = 'Primary Current HMR must be greater than Primary Previous HMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.currentPrimaryKmrController.text.isEmpty) {
      setState(() {
        _controller.currentPrimaryKmrErrorText = 'Please enter Primary Current KMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.currentPrimaryKmrController.text) <= 0) {
      setState(() {
        _controller.currentPrimaryKmrErrorText = 'Primary Current KMR  must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.currentPrimaryKmrValueNotifier.value) > double.parse(_controller.currentPrimaryKmrController.text)) {
      setState(() {
        _controller.currentPrimaryKmrErrorText = 'Primary Current KMR  must be greater than Primary Previous KMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.primaryQtyController.text.isEmpty) {
      setState(() {
        _controller.primaryQtyErrorText = 'Please enter primary qty';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.primaryQtyController.text) <= 0) {
      setState(() {
        _controller.primaryQtyErrorText = 'Primary qty must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && _controller.currentSecondaryHmrController.text.isEmpty) {
      setState(() {
        _controller.currentSecondaryHmrErrorText = 'Please enter Secondary Current HMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && double.parse(_controller.currentSecondaryHmrController.text) <= 0) {
      setState(() {
        _controller.currentSecondaryHmrErrorText = 'Secondary Current HMR must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value &&
        double.parse(_controller.currentSecondaryHmrValueNotifier.value) > double.parse(_controller.currentSecondaryHmrController.text)) {
      setState(() {
        _controller.currentSecondaryHmrErrorText = 'Secondary Current HMR must be greater than Secondary Previous HMR ';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && _controller.secondaryQtyController.text.isEmpty) {
      setState(() {
        _controller.secondaryQtyErrorText.value = 'Please enter secondary qty';
        _controller.borderColor.value = Colors.red;
      });
    } else if (_controller.isSecondaryEngine.value && double.parse(_controller.secondaryQtyController.text) <= 0) {
      setState(() {
        _controller.secondaryQtyErrorText.value = 'Secondary qty must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isDisable = true;
      });

      if (_controller.primaryRateController.text.isEmpty) {
        _controller.primaryRateController.text = '0';
      }

      try {
        await _controller.insertFinalFlueFeedingAPICall(context);
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _isDisable = false;
            });
          }
        });
      } catch (e) {
        printData("Error", e);
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleCraneNo() {
    if (_controller.craneNoDropdownID.value.isEmpty) {
      setState(() {
        _controller.craneNoDropdownErrorText.value = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor.value = Colors.red;
      });
    } else {
      setState(() {
        _controller.craneNoDropdownErrorText.value = '';
        _controller.borderColor.value = Colors.black;
      });
    }
  }

  void _handlePrimaryLiter() {
    if (_controller.primaryQtyController.text.isEmpty) {
      setState(() {
        _controller.primaryQtyErrorText = 'Please enter primary qty';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.primaryQtyController.text) <= 0) {
      setState(() {
        _controller.primaryQtyErrorText = 'Primary Qty must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else {
      setState(() {
        _controller.primaryQtyErrorText = '';
        _controller.borderColor.value = Colors.black;
      });
    }
  }

  void _handleSecondaryLiter() {
    if (_controller.secondaryQtyController.text.isEmpty) {
      setState(() {
        _controller.secondaryQtyErrorText.value = 'Please enter secondary qty';
        _controller.borderColor.value = Colors.red;
      });
    } else if (double.parse(_controller.secondaryQtyController.text) <= 0) {
      setState(() {
        _controller.secondaryQtyErrorText.value = 'Secondary Qty must be greater than 0';
        _controller.borderColor.value = Colors.red;
      });
    } else {
      setState(() {
        _controller.secondaryQtyErrorText.value = '';
        _controller.borderColor.value = Colors.black;
      });
    }
  }

  void _handleHMRLastReading() {
    if (_controller.currentPrimaryHmrController.text.isEmpty) {
      _controller.currentPrimaryHmrErrorText = 'Please enter Primary Current HMR ';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentPrimaryHmrController.text) <= 0) {
      _controller.currentPrimaryHmrErrorText = 'Primary Current HMR  must be greater than 0';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentPrimaryHmrValueNotifier.value) > double.parse(_controller.currentPrimaryHmrController.text)) {
      _controller.currentPrimaryHmrErrorText = 'Primary Current HMR  must be greater than Primary Previous HMR ';
      _controller.borderColor.value = Colors.red;
    } else {
      _controller.currentPrimaryHmrErrorText = '';
      _controller.borderColor.value = Colors.black;
    }
  }

  void _handleKMRLastReading() {
    if (_controller.currentPrimaryKmrController.text.isEmpty) {
      _controller.currentPrimaryKmrErrorText = 'Please enter Primary Current KMR ';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentPrimaryKmrController.text) <= 0) {
      _controller.currentPrimaryKmrErrorText = 'Primary Current KMR  must be greater than 0';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentPrimaryKmrValueNotifier.value) > double.parse(_controller.currentPrimaryKmrController.text)) {
      _controller.currentPrimaryKmrErrorText = 'Primary Current KMR  must be greater than Primary Current Previous KMR ';
      _controller.borderColor.value = Colors.red;
    } else {
      _controller.currentPrimaryKmrErrorText = '';
      _controller.borderColor.value = Colors.black;
    }
  }

  void _handleSecondaryCurrentHMRLastReading() {
    if (_controller.currentSecondaryHmrController.text.isEmpty) {
      _controller.currentSecondaryHmrErrorText = 'Please enter Secondary Current HMR ';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentSecondaryHmrController.text) <= 0) {
      _controller.currentSecondaryHmrErrorText = 'Secondary Current HMR  must be greater than 0';
      _controller.borderColor.value = Colors.red;
    } else if (double.parse(_controller.currentSecondaryHmrValueNotifier.value) > double.parse(_controller.currentSecondaryHmrController.text)) {
      _controller.currentSecondaryHmrErrorText = 'Secondary Current HMR  must be greater than Secondary Previous HMR ';
      _controller.borderColor.value = Colors.red;
    } else {
      _controller.currentSecondaryHmrErrorText = '';
      _controller.borderColor.value = Colors.black;
    }
  }
}
