import 'package:fleet_management/component/color_config.dart';
import 'package:fleet_management/model/multiple_select_model.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/utils/url.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_button.dart';
import 'package:fleet_management/widget/custom_date_format.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_progress_dialog.dart';
import 'package:fleet_management/widget/custom_searchable_dropdown.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/custom_title_text2.dart';
import 'package:fleet_management/widget/custom_without_loading_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../utils/app_utils.dart';
import 'vehicle_ticket_add_controller.dart';

class VehicleTicketAddScreen extends StatefulWidget {
  const VehicleTicketAddScreen({super.key});

  @override
  State<VehicleTicketAddScreen> createState() => _VehicleTicketAddScreenState();
}

class _VehicleTicketAddScreenState extends State<VehicleTicketAddScreen> {
  final VehicleTicketAddController _controller = Get.put(VehicleTicketAddController(Get.arguments['VehicleTicketID'].toString()));

  bool _isLoading = false;
  bool _isDisableContinue = false;
  bool _isDisableAdd = false;
  bool _isDisableSave = false;
  bool isAdmin = false;

  String emailUserID = '';

  List<MultipleSelectDropDownModel> _options = [];
  List<MultipleSelectDropDownModel> _selectedOptions = [];
  bool disableDropdown = false;

  @override
  void initState() {
    super.initState();
    if (Get.arguments['VehicleTicketID'].toString().isNotEmpty) {
      _controller.isHeaderDetailsShow = !_controller.isHeaderDetailsShow;
      _controller.isLineDetailsShow = !_controller.isLineDetailsShow;
      _controller.vehicleTicketPrefix = Get.arguments?['VehicleTicketPrefix'] ?? '';
      _controller.vehicleTicketNo = Get.arguments?['VehicleTicketNo'] ?? '';
      _controller.vehicleTicketID = Get.arguments?['VehicleTicketID'] ?? '';
      _controller.vehicleNoDropdownID = Get.arguments?['VehicleID'] ?? '';
      _controller.vehicleNoDropdownText = Get.arguments?['VehicleNo'] ?? '';
      _controller.siteNameDropdownID = Get.arguments?['SiteID'] ?? '';
      _controller.siteNameDropdownText = Get.arguments?['SiteName'] ?? '';
      _controller.ticketTypeDropdownID = Get.arguments?['TicketTypeID'] ?? '';
      _controller.ticketTypeDropdownText = Get.arguments?['TicketTypeName'] ?? '';
      _controller.selectedPriority = Get.arguments?['Priority'] ?? '';
      _controller.ticketHeaderController.text = Get.arguments?['TicketHeader'] ?? '';
      _controller.descriptionController.text = Get.arguments?['Description'] ?? '';
      _controller.selectedStatus = Get.arguments?['Status'] ?? '';
      emailUserID = Get.arguments?['EmailUserID'] ?? '';
      fetchDataWithMachine(machineId: _controller.vehicleNoDropdownID.toString());
      _controller.fetchData(Get.arguments['VehicleTicketID']);
    } else {
      _controller.vehicleTicketID = "0";
      _controller.vehicleTicketNo = "";
      _controller.vehicleTicketPrefix = "";
      isAdmin = PreferenceUtils.getIsAdmin() == 'true';
      _controller.siteNameDropdownID = PreferenceUtils.getLoginSiteId();
      _controller.siteNameDropdownText = PreferenceUtils.getLoginSiteName();
      if (!isAdmin) {
        _controller.siteNameDropdownID = PreferenceUtils.getLoginSiteId();
        _controller.siteNameDropdownText = PreferenceUtils.getLoginSiteName();
      }
      _controller.startDtController.text = CustomDatePicker.currentDate();
      _controller.endDtController.text = CustomDatePicker.currentDate();
    }
  }

  @override
  void dispose() {
    _controller.ticketHeaderController.dispose();
    _controller.descriptionController.dispose();
    _controller.startDtController.dispose();
    _controller.endDtController.dispose();
    _controller.notesController.dispose();
    _controller.addChecklistController.dispose();
    _controller.notesCheckListController.dispose();
    super.dispose();
  }

  Future<void> fetchDataWithMachine({String? machineId}) async {
    final url = Uri.parse('$vehicleTicketGetUserMailURL?MstrSiteID=${PreferenceUtils.getLoginSiteId()}&MstrCraneID=$machineId');

    final headers = {'Content-Type': 'application/json', 'Authorization': PreferenceUtils.getAuthToken()};
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final data = responseData['data']; // Access the nested list under the key 'data'
      if (data is List) {
        if (mounted) {
          setState(() {
            _options = data
                .map((data) =>
                    MultipleSelectDropDownModel(value: data['value'].toString(), text: data['text'].toString(), username: data['Username'].toString()))
                .toList();
            _selectedOptions = _options.where((option) => emailUserID.split(',').contains(option.value)).toList();
          });
        }
      } else {
        throw Exception('Invalid data format');
      }
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: CustomAppBar(
            title: '${PreferenceUtils.getTitleName()} Ticket',
          ),
          body: _buildUI(),
        ),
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

  Widget _buildUI() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() => _machineNoDropdownFun()),
            const SizedBox(height: 23),
            Obx(() => _siteNameDropdownFun()),
            const SizedBox(height: 23),
            //MultiSelectDialogField
            Visibility(
              visible: false,
              child: MultiSelectDialogField(
                isDismissible: false,
                buttonIcon: const Icon(
                  Icons.arrow_drop_down_sharp,
                  color: Colors.black,
                ),
                buttonText: const Text("<Select Multiple User>",
                    style: TextStyle(
                      color: Colors.black,
                      //fontSize: 16,
                    )),
                selectedItemsTextStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black),
                confirmText: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.black),
                ),
                cancelText: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black),
                ),
                title: const Center(
                  child: Text(
                    'Select Multiple User',
                    //style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18),
                  ),
                ),
                dialogHeight: 200,
                dialogWidth: MediaQuery.sizeOf(context).width,
                searchable: true,
                checkColor: Colors.white,
                selectedColor: ColorConfig.lightPrimaryColor,
                backgroundColor: Colors.white,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black), // Border color
                  borderRadius: BorderRadius.circular(8.0), // Border radius
                ),
                items: _options.map((option) => MultiSelectItem<MultipleSelectDropDownModel>(option, option.text)).toList(),
                initialValue: _selectedOptions,
                onConfirm: (values) {
                  setState(() {
                    _controller.userNameDropdownCheck = false;
                    _selectedOptions = values;
                    List<String> stringList = _selectedOptions.map((e) => e.toString()).toList();
                    emailUserID = stringList.join(',');
                  });
                },
              ),
            ),

            Visibility(
              visible: _options.isNotEmpty,
              child: MultiSelectBottomSheetField(
                checkColor: Colors.white,
                selectedItemsTextStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black),
                selectedColor: ColorConfig.lightPrimaryColor,
                backgroundColor: Colors.white,
                isDismissible: false,
                buttonIcon: const Icon(
                  Icons.arrow_drop_down_sharp,
                ),
                initialChildSize: 0.6,
                // Set initial height to 80% of the screen height
                maxChildSize: 0.6,
                // Allow the bottom sheet to expand up to 80% of the screen height
                listType: MultiSelectListType.LIST,
                buttonText: const Text(
                  "<Select Multiple User>",
                ),
                searchable: true,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: emailUserID.isEmpty && _controller.userNameDropdownCheck
                          ? _controller.borderColor
                          : PreferenceUtils.getIsTheme()
                              ? Colors.white
                              : Colors.black),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                confirmText: const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.black),
                ),
                cancelText: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black),
                ),
                title: const Center(
                  child: Text(
                    'Select Multiple User',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500, fontSize: 18),
                  ),
                ),
                items: _options.map((option) => MultiSelectItem<MultipleSelectDropDownModel>(option, option.username)).toList(),
                initialValue: _selectedOptions,
                onConfirm: (values) {
                  setState(() {
                    _controller.userNameDropdownCheck = false;
                    _selectedOptions = values.cast<MultipleSelectDropDownModel>();
                    List<String> stringList = _selectedOptions.map((e) => e.toString()).toList();
                    emailUserID = stringList.join(',');
                  });
                },
                chipDisplay: MultiSelectChipDisplay(
                  //scroll: true,
                  onTap: (value) {
                    /*setState(() {
          _controller.userNameDropdownCheck = true;
          _selectedOptions.remove(value);
          List<String> stringList =
              _selectedOptions.map((e) => e.toString()).toList();
          emailUserID = stringList.join(',');
        });*/
                  },
                ),
              ),
            ),

            Visibility(
                visible: _controller.userNameDropdownCheck && emailUserID.isEmpty,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 10, bottom: 0),
                  child: Text(
                    'Please select one user email',
                    style: TextStyle(color: Colors.red[900]),
                    textAlign: TextAlign.left,
                  ),
                )),
            Visibility(visible: _options.isNotEmpty, child: const SizedBox(height: 23)),
            //Obx(() => _userNameDropdownFun()),
            //const SizedBox(height: 23),
            Obx(() => _ticketTypeDropdownFun()),
            const SizedBox(height: 23),
            //Obx(() => _roleDropdownFun()),
            //const SizedBox(height: 23),
            _priorityDropdownFun(),
            const SizedBox(height: 23),
            //_statusDropdownFun(),
            //const SizedBox(height: 23),

            //_startDtFun(),
            //const SizedBox(height: 23),
            //_endDtFun(),
            //const SizedBox(height: 23),

            /*MultiSelectDropDown.network(
              onOptionSelected: (options) {
                final values = options.map((option) => option.value).toList();
                final concatenatedValues = values.join(',');
                emailUserID = concatenatedValues;
                print(emailUserID);
              },
              networkConfig: NetworkConfig(
                url: "http://198.251.74.218/fmsapi/api/v1/getuseremailbysiteforapp",
                method: RequestMethod.get,
                queryParameters: {
                  'SiteID': PreferenceUtils.getLoginSiteId(),
                },
                headers: {
                  'Content-Type': 'application/json',
                  //'Authorization': PreferenceUtils.getAuthToken()
                },
              ),
              chipConfig: const ChipConfig(wrapType: WrapType.wrap),
              responseParser: (response) {
                print(response);
                final list = (response as List<dynamic>).map((e) {
                  final item = e as Map<String, dynamic>;
                  return ValueItem(
                    label: item['text'],
                    value: item['value'].toString(), // Parse value as string
                  );
                }).toList();

                return Future.value(list);
              },
              responseErrorBuilder: ((context, body) {
                print(body);
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Error fetching the data'),
                );
              }),
            ),
            const SizedBox(height: 23),*/

            TextFormField(
              //enabled: _controller.isHeaderDetailsShow,
              onChanged: (val) {
                _handleTicketHeader();
              },
              enabled: true,
              controller: _controller.ticketHeaderController,
              maxLines: null,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                LengthLimitingTextInputFormatter(255),
              ],
              decoration: InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Ticket Header',
                  prefixIcon: const Icon(Icons.height),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  errorMaxLines: 2,
                  errorText: _controller.ticketHeaderErrorText.isNotEmpty ? _controller.ticketHeaderErrorText : null),
              //style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 23),
            TextFormField(
              //enabled: _controller.isHeaderDetailsShow,
              onChanged: (val) {
                _handleDescription();
              },
              enabled: true,
              controller: _controller.descriptionController,
              maxLines: null,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                LengthLimitingTextInputFormatter(500),
              ],
              decoration: InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Description',
                  prefixIcon: const Icon(Icons.message),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  errorMaxLines: 2,
                  errorText: _controller.descriptionErrorText.isNotEmpty ? _controller.descriptionErrorText : null),
              //style: const TextStyle(color: Colors.black),
            ),
            const SizedBox(height: 23),
            Visibility(
              visible: false,
              child: TextFormField(
                enabled: true,
                controller: _controller.notesController,
                maxLines: null,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(500),
                ],
                decoration: const InputDecoration(
                  //contentPadding: const EdgeInsets.symmetric(
                  //    vertical: 8, horizontal: 12), // Padding inside the dropdown
                  labelText: 'Remarks',
                  prefixIcon: Icon(Icons.message),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black),
              ),
            ),
            const Visibility(visible: false, child: SizedBox(height: 23)),
            Visibility(
              visible: _controller.isHeaderDetailsShow,
              child: CustomButton(
                buttonText: 'Continue',
                onPressed: () {
                  //_validation();
                  _validationClub();
                },
                isLoading: _isLoading,
                isDisable: _isDisableContinue,
              ),
            ),
            Visibility(visible: _controller.isLineDetailsShow, child: _lineDetailsUI()),
          ],
        ),
      ),
    );
  }

  Widget _machineNoDropdownFun() {
    bool disableDropdown = _controller.vehicleNoListFinal.length <= 1;

    if (disableDropdown) {
      _controller.vehicleNoDropdownID = _controller.vehicleNoListFinal.isNotEmpty ? _controller.vehicleNoListFinal.first['value'] : null;

      if (_controller.vehicleNoDropdownID != null) {
        _controller.vehicleNoDropdownText = _controller.vehicleNoListFinal.isNotEmpty ? _controller.vehicleNoListFinal.first['Text'] : null;

        fetchDataWithMachine(machineId: _controller.vehicleNoDropdownID.toString());
      }
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          labelText: "${PreferenceUtils.getTitleName()} No",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.vehicleDropdownErrorText.isNotEmpty ? _controller.vehicleDropdownErrorText : null),
      hint: Text('Selected ${PreferenceUtils.getTitleName()} No', style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.vehicleNoDropdownID ?? (_controller.vehicleNoListFinal.length <= 1 ? _controller.vehicleNoDropdownID : null),
      onChanged: disableDropdown || !_controller.isHeaderDetailsShow
          ? null
          : (newValue) {
              setState(() {
                _controller.vehicleNoDropdownID = newValue!;
                _handleVehicleNo();
                final selectedItem = _controller.vehicleNoListFinal.firstWhere(
                  (item) => item['value'] == newValue,
                  orElse: () => <String, dynamic>{},
                );
                if (selectedItem != null) {
                  _controller.vehicleNoDropdownText = selectedItem['Text'];
                  fetchDataWithMachine(machineId: _controller.vehicleNoDropdownID.toString());
                }
              });
            },
      items: _controller.vehicleNoListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(
            data['Text'],
            style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal),
          ),
        );
      }).toList(),
    );
  }

  void _showCheckTicket(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'Alert!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          content: Column(
            children: [
              Text(
                _controller.strCheckVehicleMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black), // Apply status color
              )
            ],
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: const Text(
                'Dismiss',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: () {
                //machineNoDropdownID = "";
                //machineNoDropdownText = "";
                //machineNoDropdownID = null;
                //machineNoDropdownText = null;

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _siteNameDropdownFun() {
    //FocusScope.of(context).unfocus();
    return DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: InputDecoration(
          isDense: false,
          //prefixIcon: const Icon(Icons.location_pin),
          labelText: "Site Name",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.siteDropdownErrorText.isNotEmpty ? _controller.siteDropdownErrorText : null),
      //style: const TextStyle(color: Colors.black),
      hint: const Text('Selected Site Name', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.siteNameDropdownID,
       onChanged: true /*!isAdmin || !_controller.isHeaderDetailsShow*/
          ? null
          : (newValue) {
              setState(() {
                _controller.siteNameDropdownID = newValue!;

                _handleSite();

                // Find the selected item from the list
                final selectedItem = _controller.siteNameListFinal.firstWhere(
                  (item) => item['value'] == newValue,
                  orElse: () => <String, dynamic>{},
                );

                // Print the selected item's text
                if (selectedItem != null) {
                  _controller.siteNameDropdownText = selectedItem['Text'];
                }
              });
            },
      items: _controller.siteNameListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text'], style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _userNameDropdownFun() {
    //FocusScope.of(context).unfocus();
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        isDense: false,
        prefixIcon: const Icon(Icons.person),
        labelText: "Username",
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
      hint: const Text('Selected Username'),
      value: _controller.userDropdownID,
      //onChanged: (newValue) {
      //  _vendorNameDropdownValue = newValue!;
      //},
      onChanged: !_controller.isHeaderDetailsShow
          ? null
          : (newValue) {
              setState(() {
                _controller.userDropdownID = newValue!;

                // Find the selected item from the list
                final selectedItem = _controller.userListFinal.firstWhere(
                  (item) => item['value'] == newValue,
                  orElse: () => <String, dynamic>{},
                );

                // Print the selected item's text
                if (selectedItem != null) {
                  _controller.userDropdownText = selectedItem['Text'];
                }
              });
            },
      items: _controller.userListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text']),
        );
      }).toList(),
    );
  }

  Widget _ticketTypeDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          //prefixIcon: const Icon(Icons.airplane_ticket),
          labelText: "Ticket Type",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          //focusedBorder: OutlineInputBorder(
          //  borderRadius: BorderRadius.circular(8.0),
          //  borderSide: const BorderSide(color: Colors.black),
          //),
          contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          errorMaxLines: 2,
          errorText: _controller.ticketDropdownErrorText.isNotEmpty ? _controller.ticketDropdownErrorText : null),
      //style: const TextStyle(color: Colors.black),
      hint: const Text('Selected Ticket Type', style: TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.ticketTypeDropdownID,
      //onChanged: (newValue) {
      //  _vendorNameDropdownValue = newValue!;
      //},
      onChanged: /*!_controller.isHeaderDetailsShow
          ? null
          : */
          (newValue) {
        setState(() {
          _controller.ticketTypeDropdownID = newValue!;

          _handleTicketType();

          // Find the selected item from the list
          final selectedItem = _controller.ticketTypeListFinal.firstWhere(
            (item) => item['value'] == newValue,
            orElse: () => <String, dynamic>{},
          );

          // Print the selected item's text
          if (selectedItem != null) {
            _controller.ticketTypeDropdownText = selectedItem['Text'];
          }
        });
      },
      items: _controller.ticketTypeListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text'], style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _roleDropdownFun() {
    //FocusScope.of(context).unfocus();
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        isDense: false,
        prefixIcon: const Icon(Icons.person),
        labelText: "Role",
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
      hint: const Text('Selected Role'),
      value: _controller.roleDropdownID,
      onChanged: !_controller.isHeaderDetailsShow
          ? null
          : (newValue) {
              setState(() {
                _controller.roleDropdownID = newValue!;

                // Find the selected item from the list
                final selectedItem = _controller.roleListFinal.firstWhere(
                  (item) => item['value'] == newValue,
                  orElse: () => <String, dynamic>{},
                );

                // Print the selected item's text
                if (selectedItem != null) {
                  _controller.roleDropdownText = selectedItem['Text'];
                }
              });
            },
      items: _controller.roleListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data['value'],
          child: Text(data['Text']),
        );
      }).toList(),
    );
  }

  Widget _priorityDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          isDense: false,
          //prefixIcon: const Icon(Icons.priority_high),
          labelText: "Priority",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
            borderSide: BorderSide(color: _controller.borderColor),
          ),
          //focusedBorder: OutlineInputBorder(
          //  borderRadius: BorderRadius.circular(8.0),
          //  borderSide: const BorderSide(color: Colors.black),
          //),
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          errorMaxLines: 2,
          errorText: _controller.priorityDropdownErrorText.isNotEmpty ? _controller.priorityDropdownErrorText : null),
      //style: const TextStyle(color: Colors.black),
      value: _controller.selectedPriority,
      onChanged: /*!_controller.isHeaderDetailsShow ? null :*/
          _onPriorityChanged,
      items: _controller.priorities.map<DropdownMenuItem<String>>((String priority) {
        return DropdownMenuItem<String>(
          value: priority,
          child: Text(priority, style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  Widget _statusDropdownFun() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        isDense: false,
        prefixIcon: const Icon(Icons.priority_high),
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
      onChanged: !_controller.isHeaderDetailsShow ? null : _onStatusChanged,
      items: _controller.statues.map<DropdownMenuItem<String>>((String status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Text(status),
        );
      }).toList(),
    );
  }

  Widget _machineNoDropDownSearchFun() {
    return Visibility(
      visible: true,
      child: SearchableDropdown(
        items: _controller.vehicleNoSearchList,
        //items: _controller.machineNoSearchList.cast<Map<String, dynamic>>(),
        hintText: 'Select ${PreferenceUtils.getTitleName()} No',
        labelText: '${PreferenceUtils.getTitleName()} No',
        onChanged: (selectedItem) {
          if (kDebugMode) {
            print('Selected item: $selectedItem');
            print('Selected item: ${selectedItem['Text']}');
            print('Selected item value: ${selectedItem['value']}');
          }
        },
      ),
    );
  }

  Widget _siteNameDropDownSearchFun() {
    return Visibility(
      visible: true,
      child: SearchableDropdown(
        items: _controller.siteNameSearchList,
        //items: _controller.machineNoSearchList.cast<Map<String, dynamic>>(),
        hintText: 'Select Site From',
        labelText: 'Site From',
        onChanged: (selectedItem) {
          if (kDebugMode) {
            print('Selected item: $selectedItem');
            print('Selected item: ${selectedItem['Text']}');
            print('Selected item value: ${selectedItem['value']}');
          }
        },
      ),
    );
  }

  Widget _userNameSearchSearchFun() {
    return Visibility(
      visible: true,
      child: SearchableDropdown(
        items: _controller.userSearchList,
        //items: _controller.machineNoSearchList.cast<Map<String, dynamic>>(),
        hintText: 'Select Site To',
        labelText: 'Site To',
        onChanged: (selectedItem) {
          if (kDebugMode) {
            print('Selected item: $selectedItem');
            print('Selected item: ${selectedItem['Text']}');
            print('Selected item value: ${selectedItem['value']}');
          }
        },
      ),
    );
  }

  Widget _ticketTypeSearchSearchFun() {
    return Visibility(
      visible: true,
      child: SearchableDropdown(
        items: _controller.ticketTypeSearchList,
        //items: _controller.machineNoSearchList.cast<Map<String, dynamic>>(),
        hintText: 'Select Ticket Type',
        labelText: 'Ticket Type',
        onChanged: (selectedItem) {
          if (kDebugMode) {
            print('Selected item: $selectedItem');
            print('Selected item: ${selectedItem['Text']}');
            print('Selected item value: ${selectedItem['value']}');
          }
        },
      ),
    );
  }

  Widget _roleSearchSearchFun() {
    return Visibility(
      visible: true,
      child: SearchableDropdown(
        items: _controller.roleSearchList,
        //items: _controller.machineNoSearchList.cast<Map<String, dynamic>>(),
        hintText: 'Select Role',
        labelText: 'Role',
        onChanged: (selectedItem) {
          if (kDebugMode) {
            print('Selected item: $selectedItem');
            print('Selected item: ${selectedItem['Text']}');
            print('Selected item value: ${selectedItem['value']}');
          }
        },
      ),
    );
  }

  Widget _startDtFun() {
    return GestureDetector(
      onTap: () async {
        FocusScope.of(context).unfocus();
        CustomDatePicker.futureDateDisable(context, _controller.startDtController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.startDtController,
        decoration: const InputDecoration(
          labelText: 'Start Date',
          prefixIcon: Icon(Icons.date_range),
          border: OutlineInputBorder(
              //borderSide: BorderSide(color: Colors.black), // Set border color
              ),
          //contentPadding: const EdgeInsets.symmetric(
          //    vertical: 8, horizontal: 12), // Padding inside the dropdown
        ),
        style: const TextStyle(color: Colors.black),
      ),
    );
  }

  Widget _endDtFun() {
    return GestureDetector(
      onTap: () async {
        FocusScope.of(context).unfocus();
        CustomDatePicker.futureDateDisable(context, _controller.endDtController);
      },
      child: TextFormField(
        enabled: false,
        controller: _controller.endDtController,
        decoration: const InputDecoration(
          labelText: 'Start Date',
          prefixIcon: Icon(Icons.date_range),
          border: OutlineInputBorder(
              //borderSide: BorderSide(color: Colors.black), // Set border color
              ),
          //contentPadding: const EdgeInsets.symmetric(
          //    vertical: 8, horizontal: 12), // Padding inside the dropdown
        ),
        style: const TextStyle(color: Colors.black),
      ),
    );
  }

  Widget _lineDetailsUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CustomTitleText2(visible: true, text: "Crane Ticket Details"),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  TextFormField(
                    enabled: true,
                    onChanged: (val) {
                      _handleCheckListName();
                    },
                    controller: _controller.addChecklistController,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [LengthLimitingTextInputFormatter(255)],
                    decoration: InputDecoration(
                        labelText: 'Add Checklist',
                        prefixIcon: const Icon(Icons.checklist),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.checkListErrorText.isNotEmpty ? _controller.checkListErrorText : null),
                    //style: const TextStyle(color: Colors.black),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  TextFormField(
                    enabled: true,
                    maxLines: null,
                    onChanged: (val) {
                      _handleCheckListNotes();
                    },
                    controller: _controller.notesCheckListController,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [LengthLimitingTextInputFormatter(255)],
                    decoration: InputDecoration(
                        labelText: 'Notes',
                        prefixIcon: const Icon(Icons.message),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0), borderSide: BorderSide(color: _controller.borderColor)),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                        errorMaxLines: 2,
                        errorText: _controller.checkListNotesErrorText.isNotEmpty ? _controller.checkListNotesErrorText : null),
                    //style: const TextStyle(color: Colors.black),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Visibility(
              visible: false,
              child: SizedBox(
                width: 100,
                child: CustomButtonWithoutLoading(
                    buttonText: 'Save',
                    onPressed: () {
                      _validationClubCheckList();
                    }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: Visibility(
              visible: true,
              child: AbsorbPointer(
                absorbing: _isDisableAdd,
                child: Opacity(
                  opacity: _isDisableAdd ? 0.5 : 1.0,
                  child: _controller.checkListDetailsID == "0"
                      ? ElevatedButton.icon(
                          onPressed: () {
                            //_validationCheckList();
                            _validationClubCheckList();
                            //_addChecklistItem(_controller.addChecklistController.text);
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
                            //padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                            //  const EdgeInsets.all(16.0), // Adjust the padding as needed
                            //),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () {
                            _validationClubCheckList();
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStateProperty.all<Color>(ColorConfig.lightPrimaryColor),
                            shape: WidgetStateProperty.all<OutlinedBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0), // Adjust the radius as needed
                              ),
                            ),
                            //padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                            //  const EdgeInsets.all(16.0), // Adjust the padding as needed
                            //),
                          ),
                          child: Text('Update', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
                        ),
                ),
              ),
            )),
            const SizedBox(width: 15),
            Expanded(
                child: Visibility(
              visible: true,
              child: AbsorbPointer(
                absorbing: _isDisableAdd,
                child: Opacity(
                  opacity: _isDisableAdd ? 0.5 : 1.0,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _controller.checkListDetailsID = "0";
                        _controller.addChecklistController.clear();
                        _controller.notesCheckListController.clear();
                        _controller.addChecklistController.text = '';
                        _controller.notesCheckListController.text = '';
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
                      shape: WidgetStateProperty.all<OutlinedBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0), // Adjust the radius as needed
                        ),
                      ),
                      //padding: MaterialStateProperty.all<EdgeInsetsGeometry>(
                      //  const EdgeInsets.all(16.0), // Adjust the padding as needed
                      //),
                    ),
                    child: Text('Clear', style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.white : Colors.white)),
                  ),
                ),
              ),
            )),
          ],
        ),
        Obx(() => _uiLineDetailsShow()),
      ],
    );
  }

  Widget _uiLineDetailsShow() {
    return Column(
      children: [
        if (_controller.lstAddCheckList.isNotEmpty)
          const SizedBox(
            height: 15,
          ),
        if (_controller.lstAddCheckList.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _controller.lstAddCheckList.length,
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
        if (_controller.lstAddCheckList.isNotEmpty)
          const SizedBox(
            height: 23,
          ),
        if (_controller.lstAddCheckList.isNotEmpty)
          CustomButton(
            buttonText: 'Finish',
            onPressed: () async {
              /*setState(() {
                _isLoading = true;
                _isDisableSave = true;
              });

              try {
                await _controller.insertFinalTicketAPICall(
                    context,
                    _controller.machineTicketID,
                    _controller.ticketTypeDropdownID.toString(),
                    _controller.ticketHeaderController.text,
                    _controller.descriptionController.text,
                    _controller.machineNoDropdownID.toString(),
                    _controller.machineNoDropdownText.toString(),
                    _controller.siteNameDropdownID.toString(),
                    //_controller.userDropdownID.toString(),
                    PreferenceUtils.getLoginUserId(),
                    _controller.selectedPriority.toString(),
                    _controller.selectedStatus.toString(),
                    "0",
                    PreferenceUtils.getLoginUserId(),
                    CustomDatePicker.currentDate(),
                    "0",
                    "0",
                    _controller.siteNameDropdownText.toUpperCase(),
                    //_controller.userDropdownText,
                    PreferenceUtils.getLoginUserName(),
                    _controller.ticketTypeDropdownText,
                    _controller.machineTicketNo,
                    _controller.machineTicketPrefix,
                    emailUserID);

                Future.delayed(const Duration(seconds: 3), () {
                  if (mounted) {
                    // Check if the widget is still mounted before calling setState
                    setState(() {
                      _isDisableSave = false;
                    });
                  }
                });
              } catch (e) {
                //Get.snackbar('Error', e.toString(),
                //    backgroundColor: Colors.red,
                //    snackPosition: SnackPosition.BOTTOM,
                //    margin: const EdgeInsets.all(16.0));

                CustomSnackBarHelper.showGetXCustomSnackBar(
                    message: e.toString());
              } finally {
                setState(() {
                  _isLoading = false;
                });
              }*/

              _validationFinalSaveClub();
            },
            isLoading: _isLoading,
            isDisable: _isDisableSave,
          ),
      ],
    );
  }

  Widget _lineDetailsListUI(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Visibility(
                  visible: true,
                  child: /*Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Text(
                      "${index + 1}. ${_controller.lstAddCheckList[index]['Note']}"),
                ),*/

                      ListTile(
                    title: Text("${index + 1} . CheckListName : ${_controller.lstAddCheckList[index]['CheckListItem']}"),
                    subtitle: Text("      Note :  ${_controller.lstAddCheckList[index]['Note']}"), // Set selected tile color to light grey
                  )),
            ),
            IconButton(
                visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                onPressed: () async {
                  try {
                    await _controller.deleteAddCheckListAPICall(context, _controller.lstAddCheckList[index]['TicketCheckListID'], "0", "0", "0",
                        PreferenceUtils.getLoginUserId(), CustomDatePicker.currentDate(), "0", "0");
                  } catch (e) {
                    //Get.snackbar('Error', e.toString(),
                    //    backgroundColor: Colors.red,
                    //    snackPosition: SnackPosition.BOTTOM,
                    //    margin: const EdgeInsets.all(16.0));

                    CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                  }
                },
                icon: const Icon(
                  Icons.delete,
                  color: Colors.red,
                  size: 20,
                ))
          ],
        )
      ],
    );
  }

  Widget _listUI(int index) {
    return Column(
      children: [
        CustomListRow(label: 'CheckListName', value: _controller.lstAddCheckList[index]['CheckListItem']),
        CustomListRow(label: 'Notes', value: _controller.lstAddCheckList[index]['Note'] ?? ""),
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
                          _controller.checkListDetailsID = _controller.lstAddCheckList[index]['TicketCheckListID'];
                          _controller.addChecklistController.text = _controller.lstAddCheckList[index]['CheckListItem'];
                          _controller.notesCheckListController.text = _controller.lstAddCheckList[index]['Note'];
                        });
                      },
                      icon: const Icon(
                        Icons.edit,
                      )),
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
                        await _controller.deleteAddCheckListAPICall(context, _controller.lstAddCheckList[index]['TicketCheckListID'], "0", "0", "0",
                            PreferenceUtils.getLoginUserId(), CustomDatePicker.currentDate(), "0", "0");
                      } catch (e) {
                        //Get.snackbar('Error', e.toString(),
                        //    backgroundColor: Colors.red,
                        //    snackPosition: SnackPosition.BOTTOM,
                        //    margin: const EdgeInsets.all(16.0));

                        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
                      }
                    },
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    )),
              ),
            )
          ],
        ),
        const SizedBox(
          height: 5,
        )
      ],
    );
  }

  void _onPriorityChanged(String? newValue) {
    setState(() {
      _controller.selectedPriority = newValue!;

      _handlePriority();
    });
  }

  void _onStatusChanged(String? newValue) {
    setState(() {
      _controller.selectedStatus = newValue!;
    });
  }

  void _validationClubCheckList() async {
    if (_controller.addChecklistController.text.isEmpty) {
      setState(() {
        _controller.checkListErrorText = 'Please enter check list name';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.notesCheckListController.text.isEmpty) {
      setState(() {
        _controller.checkListNotesErrorText = 'Please enter check list notes';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isDisableAdd = true;
      });

      try {
        await _controller.insertAddCheckListAPICall(
            context,
            _controller.checkListDetailsID,
            _controller.vehicleTicketID,
            _controller.notesCheckListController.text,
            _controller.addChecklistController.text,
            "0",
            PreferenceUtils.getLoginUserId(),
            CustomDatePicker.currentDate(),
            "0",
            "0");

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _isDisableAdd = false;
            });
          }
        });
      } catch (e) {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      }
    }
  }

  void _handleCheckListName() {
    if (_controller.addChecklistController.text.isEmpty) {
      setState(() {
        _controller.checkListErrorText = 'Please enter check list name';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.checkListErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleCheckListNotes() {
    if (_controller.notesCheckListController.text.isEmpty) {
      setState(() {
        _controller.checkListNotesErrorText = 'Please enter check list notes';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.checkListNotesErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _validationClub() async {
    if (_controller.vehicleNoDropdownID == null) {
      setState(() {
        _controller.vehicleDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.siteNameDropdownID == null) {
      setState(() {
        _controller.siteDropdownErrorText = 'Please select site name';
        _controller.borderColor = Colors.red;
      });
    } else if (emailUserID.isEmpty) {
      setState(() {
        _controller.userNameDropdownCheck = true;
        _controller.userDropdownErrorText = 'Please select one user';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.ticketTypeDropdownID == null) {
      setState(() {
        _controller.ticketDropdownErrorText = 'Please select ticket type';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.selectedPriority == '<SELECT>') {
      setState(() {
        _controller.priorityDropdownErrorText = 'Please select priority';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.ticketHeaderController.text.isEmpty) {
      setState(() {
        _controller.ticketHeaderErrorText = 'Please enter ticket header';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.descriptionController.text.isEmpty) {
      setState(() {
        _controller.descriptionErrorText = 'Please enter description';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _isLoading = true;
        _isDisableContinue = true;
      });

      try {
        await _controller.insertHeaderTicketAPICall(
            context,
            _controller.vehicleTicketID,
            _controller.ticketTypeDropdownID.toString(),
            _controller.ticketHeaderController.text,
            _controller.descriptionController.text,
            _controller.vehicleNoDropdownID.toString(),
            _controller.vehicleNoDropdownText.toString(),
            _controller.siteNameDropdownID.toString(),
            //_controller.userDropdownID.toString(),
            //PreferenceUtils.getLoginUserId(),
            _controller.selectedPriority.toString(),
            _controller.selectedStatus.toString(),
            "0",
            PreferenceUtils.getLoginUserId(),
            CustomDatePicker.currentDate(),
            "0",
            "0",
            _controller.siteNameDropdownText,
            //_controller.userDropdownText,
            PreferenceUtils.getLoginUserName(),
            _controller.ticketTypeDropdownText,
            _controller.vehicleTicketNo,
            _controller.vehicleTicketPrefix,
            emailUserID);

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // Check if the widget is still mounted before calling setState
            setState(() {
              _isDisableContinue = false;
            });
          }
        });
      } catch (e) {
        //Get.snackbar('Error', e.toString(),
        //    backgroundColor: Colors.red,
        //    snackPosition: SnackPosition.BOTTOM,
        //    margin: const EdgeInsets.all(16.0));

        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _validationFinalSaveClub() async {
    if (_controller.vehicleNoDropdownID == null) {
      setState(() {
        _controller.vehicleDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.siteNameDropdownID == null) {
      setState(() {
        _controller.siteDropdownErrorText = 'Please select site name';
        _controller.borderColor = Colors.red;
      });
    } else if (emailUserID.isEmpty) {
      setState(() {
        _controller.userNameDropdownCheck = true;
        _controller.userDropdownErrorText = 'Please select one user';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.ticketTypeDropdownID == null) {
      setState(() {
        _controller.ticketDropdownErrorText = 'Please select ticket type';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.selectedPriority == '<SELECT>') {
      setState(() {
        _controller.priorityDropdownErrorText = 'Please select priority';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.ticketHeaderController.text.isEmpty) {
      setState(() {
        _controller.ticketHeaderErrorText = 'Please enter ticket header';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.descriptionController.text.isEmpty) {
      setState(() {
        _controller.descriptionErrorText = 'Please enter description';
        _controller.borderColor = Colors.red;
      });
    } else if (_controller.lstAddCheckList.isEmpty) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: 'Please attach one checklist item');
    } else {
      setState(() {
        _isLoading = true;
        _isDisableSave = true;
      });

      try {
        await _controller.insertFinalTicketAPICall(
            context,
            _controller.vehicleTicketID,
            _controller.ticketTypeDropdownID.toString(),
            _controller.ticketHeaderController.text,
            _controller.descriptionController.text,
            _controller.vehicleNoDropdownID.toString(),
            _controller.vehicleNoDropdownText.toString(),
            _controller.siteNameDropdownID.toString(),
            _controller.selectedPriority.toString(),
            _controller.selectedStatus.toString(),
            "0",
            PreferenceUtils.getLoginUserId(),
            CustomDatePicker.currentDate(),
            "0",
            "0",
            _controller.siteNameDropdownText.toUpperCase(),
            //_controller.userDropdownText,
            PreferenceUtils.getLoginUserName(),
            _controller.ticketTypeDropdownText,
            _controller.vehicleTicketNo,
            _controller.vehicleTicketPrefix,
            emailUserID);

        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            // Check if the widget is still mounted before calling setState
            setState(() {
              _isDisableSave = false;
            });
          }
        });
      } catch (e) {
        //Get.snackbar('Error', e.toString(),
        //    backgroundColor: Colors.red,
        //    snackPosition: SnackPosition.BOTTOM,
        //    margin: const EdgeInsets.all(16.0));

        CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleVehicleNo() {
    if (_controller.vehicleNoDropdownID == null) {
      setState(() {
        _controller.vehicleDropdownErrorText = 'Please select ${PreferenceUtils.getTitleName().toLowerCase()} no';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.vehicleDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleSite() {
    if (_controller.siteNameDropdownID == null) {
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

  void _handleTicketType() {
    if (_controller.ticketTypeDropdownID == null) {
      setState(() {
        _controller.ticketDropdownErrorText = 'Please select ticket type';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.ticketDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handlePriority() {
    if (_controller.selectedPriority == '<SELECT>') {
      setState(() {
        _controller.priorityDropdownErrorText = 'Please select priority';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.priorityDropdownErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleTicketHeader() {
    if (_controller.ticketHeaderController.text.isEmpty) {
      setState(() {
        _controller.ticketHeaderErrorText = 'Please enter ticket header';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.ticketHeaderErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }

  void _handleDescription() {
    if (_controller.descriptionController.text.isEmpty) {
      setState(() {
        _controller.descriptionErrorText = 'Please enter description';
        _controller.borderColor = Colors.red;
      });
    } else {
      setState(() {
        _controller.descriptionErrorText = '';
        _controller.borderColor = Colors.black;
      });
    }
  }
}
