import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api/dio_client.dart';
import '../../../utils/constants.dart';
import '../../../utils/network.dart';
import '../../../utils/url.dart';
import '../vehicle_ticket_list_view_controller.dart';

class VehicleTicketAddController extends GetxController {
  var isLoading = false.obs;

  List<Map<String, dynamic>> vehicleNoSearchList = [];
  List<Map<String, dynamic>> siteNameSearchList = [];
  List<Map<String, dynamic>> userSearchList = [];
  List<Map<String, dynamic>> ticketTypeSearchList = [];
  List<Map<String, dynamic>> roleSearchList = [];

  List<dynamic> userEmailListFinal = [].obs;
  List<dynamic> vehicleNoListFinal = [].obs;
  String? vehicleNoDropdownID;
  String? vehicleNoDropdownText;

  List<dynamic> siteNameListFinal = [].obs;
  String? siteNameDropdownID;
  String siteNameDropdownText = '';

  List<dynamic> userListFinal = [].obs;
  String? userDropdownID;
  String userDropdownText = '';

  List<dynamic> ticketTypeListFinal = [].obs;
  String? ticketTypeDropdownID;
  String ticketTypeDropdownText = '';

  List<dynamic> roleListFinal = [].obs;
  String? roleDropdownID;
  String roleDropdownText = '';

  String selectedPriority = '<SELECT>';
  List<String> priorities = ['<SELECT>', 'HIGHER', 'MEDIUM', 'LOWER'];

  String selectedStatus = 'OPEN';
  List<String> statues = ['OPEN', 'PENDING', 'CLOSE'];

  final TextEditingController ticketHeaderController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController startDtController = TextEditingController();
  final TextEditingController endDtController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final TextEditingController addChecklistController = TextEditingController();
  final TextEditingController notesCheckListController = TextEditingController();

  String vehicleTicketNo = '';
  String vehicleTicketPrefix = '';
  String vehicleTicketID = '';
  String checkListDetailsID = '0';

  bool isHeaderDetailsShow = true;
  bool isLineDetailsShow = false;

  var lstAddCheckList = <Map<String, dynamic>>[].obs;

  bool isContinue = true;
  bool isCheckVehicleTicket = false;

  //ValueNotifier<bool> isCheckMachineTicket = ValueNotifier<bool>(false);

  String strCheckVehicleMsg = '';

  Color borderColor = Colors.black;
  String vehicleDropdownErrorText = '';
  String siteDropdownErrorText = '';
  String userDropdownErrorText = '';
  bool userNameDropdownCheck = false;
  String ticketDropdownErrorText = '';
  String priorityDropdownErrorText = '';
  String ticketHeaderErrorText = '';
  String descriptionErrorText = '';
  String checkListErrorText = '';
  String checkListNotesErrorText = '';

  VehicleTicketAddController(String vTicketId) {
    vehicleTicketID = vTicketId;
  }

  @override
  void onInit() {
    super.onInit();
    fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
    _fetchSiteNameAPICall();
    //_fetchUserNameAPICall(PreferenceUtils.getLoginSiteId());
    _fetchTicketTypeAPICall("", "", "");
    //_fetchUserEmailAPICall(PreferenceUtils.getLoginSiteId());
    //_fetchRoleAPICall("", "", "");
  }

  // ignore: unused_element
  Future<void> _fetchUserEmailAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'SiteID': siteId,
          // 'UserID': PreferenceUtils.getLoginUserId(),
        };

        final response = await DioClient().getQueryParam(vehicleTicketGetUserMailURL, queryParams: params);
        printData("title", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          userEmailListFinal.assignAll(response['data']);
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> fetchVehicleNoDropdownAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
          'UserID': PreferenceUtils.getLoginUserId(),
          'TransactionID': Get.arguments?['VehicleTicketID'] ?? '',
          'TransactionType': 'craneticket',
        };

        final response = await DioClient().getQueryParam(getCraneNoURL, queryParams: params);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          vehicleNoListFinal.assignAll(response['data']);

          vehicleNoSearchList.clear();
          List<dynamic> data = response['data'];
          vehicleNoSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> _fetchSiteNameAPICall() async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'UserID': PreferenceUtils.getLoginUserId(),
        };

        final response = await DioClient().getQueryParam(getSiteNameByUser, queryParams: params);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          siteNameListFinal.assignAll(response['data']);

          siteNameSearchList.clear();
          List<dynamic> data = response['data'];
          siteNameSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  // ignore: unused_element
  Future<void> _fetchUserNameAPICall(String siteId) async {
    try {
      if (await Network.isConnected()) {
        final Map<String, dynamic> params = {
          'MstrSiteID': siteId,
        };

        final response = await DioClient().getQueryParam(userNameURL, queryParams: params);
        printData("title", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          userListFinal.assignAll(response['data']);

          userSearchList.clear();
          List<dynamic> data = response['data'];
          userSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> _fetchTicketTypeAPICall(String rentId, String rentDetailsId, String vendorId) async {
    try {
      if (await Network.isConnected()) {
        /*final Map<String, dynamic> params = {
          'ItemRentInID': rentId,
          'DDLName': 'ItemName',
          'ItemRentInDetailID': rentDetailsId,
          'VendorID': vendorId,
        };*/

        final response = await DioClient().getQueryParam(ticketTypeURL);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          ticketTypeListFinal.assignAll(response['data']);

          ticketTypeSearchList.clear();
          List<dynamic> data = response['data'];
          ticketTypeSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  // ignore: unused_element
  Future<void> _fetchRoleAPICall(String rentId, String rentDetailsId, String vendorId) async {
    try {
      if (await Network.isConnected()) {
        /*final Map<String, dynamic> params = {
          'ItemRentInID': rentId,
          'DDLName': 'ItemName',
          'ItemRentInDetailID': rentDetailsId,
          'VendorID': vendorId,
        };*/

        final response = await DioClient().getQueryParam(roleURL);
        printData("title", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          roleListFinal.assignAll(response['data']);

          roleSearchList.clear();
          List<dynamic> data = response['data'];
          roleSearchList.addAll(data.map((item) {
            return {
              'Text': item['Text'],
              'value': item['value'],
            };
          }).toList());
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
  }

  Future<void> insertHeaderTicketAPICall(
    BuildContext context,
    String vehicleTicketId,
    String ticketTypeId,
    String ticketHeader,
    String description,
    String vehicleId,
    String vehicleName,
    String siteId,
    String priority,
    String status,
    String flagDeleted,
    String createdBy,
    String createdDate,
    String updateBy,
    String updateDate,
    String siteName,
    String userName,
    String ticketType,
    String vehicleTicketNo,
    String vehiclePrefix,
    String emailUserId,
  ) async {
    try {
      isLoading.value = true;

      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneTicketID": vehicleTicketId,
          "Ticket_TypeID": ticketTypeId,
          "TicketHeader": ticketHeader,
          "Description": description,
          "MstrCraneID": vehicleId,
          "CraneRegistrationNumber": vehicleName,
          "MstrSiteID": siteId,
          "Priority": priority,
          "Status": status,
          "Flagdeleted": flagDeleted,
          "UserID": createdBy,
          "CreatedDate": createdDate,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate,
          "MstrSiteName": siteName,
          "Username": userName,
          "Ticket_Type": ticketType,
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "CraneTicketNo": vehicleTicketNo,
          "CraneTicketPrefix": vehiclePrefix,
          "EmailUserID": emailUserId,
          "FinancialYearID": PreferenceUtils.getLoginFinancialYearID(),
        };

        var response = await DioClient().post(vehicleTicketInsertURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          vehicleTicketID = response['insertedCraneTicketID'] ?? '';

          isHeaderDetailsShow = !isHeaderDetailsShow;
          isLineDetailsShow = !isLineDetailsShow;
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertAddCheckListAPICall(
    BuildContext context,
    String checkListId,
    String vehicleTicketId,
    String note,
    String checkListItem,
    String flagDeleted,
    String createdBy,
    String createdDate,
    String updateBy,
    String updateDate,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "TicketCheckListID": checkListId,
          "CraneTicketID": vehicleTicketId,
          "Note": note,
          "CheckListItem": checkListItem,
          "Flagdeleted": flagDeleted,
          "Createdby": createdBy,
          "CreatedDate": createdDate,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate
        };

        var response = await DioClient().post(vehicleTicketCheckListInsertURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          if (context.mounted) {
            FocusScope.of(context).unfocus();
          }
          addChecklistController.text = '';
          addChecklistController.clear();
          notesCheckListController.text = '';
          notesCheckListController.clear();
          checkListDetailsID = '0';

          fetchData(vehicleTicketID);
        } else {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteAddCheckListAPICall(
    BuildContext context,
    String checkListId,
    String vehicleTicketId,
    String note,
    String flagDeleted,
    String createdBy,
    String createdDate,
    String updateBy,
    String updateDate,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "TicketCheckListID": checkListId,
          "CraneTicketID": vehicleTicketId,
          "Note": note,
          "Flagdeleted": flagDeleted,
          "Createdby": createdBy,
          "CreatedDate": createdDate,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate
        };

        var response = await DioClient().post(vehicleTicketCheckListDeleteURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          fetchData(vehicleTicketID);
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchData(String ticketId) async {
    try {
      if (await Network.isConnected()) {
        isLoading.value = true;
        lstAddCheckList.clear();

        Map<String, dynamic> param = {
          'CraneTicketID': ticketId,
        };

        var response = await DioClient().getQueryParam(vehicleTicketCheckListURL, queryParams: param);
        printData("param", param);
        printData("title", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          final data = response['data'];
          if (data != null && data is List) {
            lstAddCheckList.addAll(data.cast<Map<String, dynamic>>());
          }
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> insertFinalTicketAPICall(
    BuildContext context,
    String vehicleTicketId,
    String ticketTypeId,
    String ticketHeader,
    String description,
    String vehicleId,
    String vehicleName,
    String siteId,
    String priority,
    String status,
    String flagDeleted,
    String createdBy,
    String createdDate,
    String updateBy,
    String updateDate,
    String siteName,
    String userName,
    String ticketType,
    String vehicleTicketNo,
    String vehicleTicketPrefix,
    String emailUserId,
  ) async {
    try {
      isLoading.value = true;

      // Check if network is available
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          "CraneTicketID": vehicleTicketId,
          "Ticket_TypeID": ticketTypeId,
          "TicketHeader": ticketHeader,
          "Description": description,
          "MstrCraneID": vehicleId,
          "CraneRegistrationNumber": vehicleName,
          "MstrSiteID": siteId,
          //"MstrUserID": userId,
          "Priority": priority,
          "Status": status,
          "Flagdeleted": flagDeleted,
          "UserID": createdBy,
          "CreatedDate": createdDate,
          "UpdatedBy": updateBy,
          "UpdatedDate": updateDate,
          "MstrSiteName": siteName,
          "Username": userName,
          "Ticket_Type": ticketType,
          "FinancialYear": PreferenceUtils.getLoginFinancialYear(),
          "CraneTicketNo": vehicleTicketNo,
          "CraneTicketPrefix": vehicleTicketPrefix,
          "EmailUserID": emailUserId,
          "FinancialYearID": PreferenceUtils.getLoginFinancialYearID(),
        };

        var response = await DioClient().post(vehicleTicketInsertURL, param);

        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message'], backgroundColor: Colors.green);

          if (context.mounted) {
            Navigator.pop(context);
          }

          final VehicleTicketListViewController controller = Get.put(VehicleTicketListViewController());
          controller.currentPage = 1.obs;
          if (controller.currentPage.value == 1) {
            controller.craneTicketList.clear();
          }

          controller.fetchVehicleNoDropdownAPICall(PreferenceUtils.getLoginSiteId());
          controller.fetchData(controller.searchController.text, controller.selectedStatus);
        } else {
          // Handle error

          CustomSnackBarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> checkVehicleTicketAPICall(BuildContext context, String vehicleId, String vehicleName) async {
    try {
      if (await Network.isConnected()) {
        Map<String, dynamic> param = {
          'MstrCraneID': vehicleId,
          'MstrSiteID': PreferenceUtils.getLoginSiteId(),
          'CraneRegistrationNumber': vehicleName,
        };

        var response = await DioClient().getQueryParam(vehicleTicketCheckOpenCloseURL, queryParams: param);
        printData("title", response);
        if (response['StatusCode'] == 200 && response['Status'] == 'OK') {
          isCheckVehicleTicket = true;
          strCheckVehicleMsg = response['Message'];

          if (isCheckVehicleTicket) {
            isContinue = true;
            if (context.mounted) {
              _showCheckTicket(context);
            }
          }
        } else {
          isCheckVehicleTicket = false;
          isContinue = false;
          strCheckVehicleMsg = '';

          // Handle error

          //SnackbarHelper.showGetXCustomSnackBar(message: response['Message']);
        }
      } else {
        // No network connectivity

        CustomSnackBarHelper.showGetXCustomSnackBar(message: Constants.networkMsg);
      }
    } catch (e) {
      // Handle error

      CustomSnackBarHelper.showGetXCustomSnackBar(message: e.toString());
    }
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
                strCheckVehicleMsg,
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
}
