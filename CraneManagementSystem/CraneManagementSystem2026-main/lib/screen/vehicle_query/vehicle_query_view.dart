import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fleet_management/screen/home/home_controller.dart';
import 'package:fleet_management/utils/app_utils.dart';
import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:fleet_management/widget/custom_msg_show.dart';
import 'package:fleet_management/widget/custom_snackbar.dart';
import 'package:fleet_management/widget/network_image_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../widget/custom_progress_dialog.dart';
import 'vehicle_query_view_controller.dart';

class VehicleQueryViewScreen extends StatefulWidget {
  const VehicleQueryViewScreen({super.key});

  @override
  State<VehicleQueryViewScreen> createState() => _VehicleQueryViewScreenState();
}

class _VehicleQueryViewScreenState extends State<VehicleQueryViewScreen> with SingleTickerProviderStateMixin {
  final VehicleQueryViewController _controller = Get.put(VehicleQueryViewController());

  bool isVehicleDisableDropdown = false;

  String mstrVehicleId = '';
  String mstrVehicleName = '';
  double labelFontSize = 13;
  double valueFontSize = 14;

  bool _isConnected = true; // Assume connected initially

  Future<void> _checkConnectivity() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      _isConnected = (connectivityResult != ConnectivityResult.none);
    });
  }

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    Connectivity().onConnectivityChanged.listen((result) {
      if (mounted) {
        setState(() {
          _isConnected = (result != ConnectivityResult.none);
          if (_isConnected) {
            _controller.fetchVehicleNoDropdownAPICall();
          }
        });
      }
    });

    mstrVehicleId = Get.arguments['VehicleID'].toString();
    mstrVehicleName = Get.arguments['VehicleName'].toString();

    _controller.tabController = TabController(length: 6, vsync: this);
    _controller.tabController.addListener(handleTabSelection);
  }

  void handleTabSelection() {
    if (_controller.tabController.indexIsChanging) {
      switch (_controller.tabController.index) {
        case 0:
          _buildSiteInfoTabContent();
        case 1:
          _buildMachineInfoTabContent();
          break;
        case 2:
          _buildUpperEngineTabContent();
          break;
        case 3:
          _buildAuxiliaryEngineTabContent();
          break;
        case 4:
          _buildExtraCraneTabContent();
          break;
        case 5:
          _buildStatusTabContent();
          break;
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    _controller.tabController.dispose();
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
            ]);
          } catch (error) {
            CustomSnackBarHelper.showGetXCustomSnackBar(message: error.toString());
          }
        },
        child: Stack(children: [
          Scaffold(
            appBar: CustomAppBar(
              title: '${PreferenceUtils.getTitleName()} Query',
            ),
            body: _isConnected
                ? Obx(() => _controller.statusCodeResp.value == 200
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                        child: Column(
                          children: [
                            Obx(() => _machineNoDropdownFun()),
                            const SizedBox(height: 15),
                            Visibility(
                              visible: true,
                              child: TabBar(
                                isScrollable: true,
                                dividerHeight: 0,
                                controller: _controller.tabController,
                                tabs: _controller.tabList,
                              ),
                            ),
                            Visibility(
                                visible: true,
                                child: Expanded(
                                    child: Center(
                                        child: TabBarView(
                                  controller: _controller.tabController,
                                  children: [
                                    Obx(() => _buildSiteInfoTabContent()),
                                    Obx(() => _buildMachineInfoTabContent()),
                                    Obx(() => _buildUpperEngineTabContent()),
                                    Obx(() => _buildAuxiliaryEngineTabContent()),
                                    Obx(() => _buildExtraCraneTabContent()),
                                    Obx(() => _buildStatusTabContent()),
                                  ],
                                )))),
                          ],
                        ),
                      )
                    : CustomMsgShow(
                        imagePath: 'assets/images/ic_no_internet.png',
                        buttonText: '',
                        msgText: Constants.noDataMsg,
                        additionalText: '\nNot Found Any Crane For This Site.\nPlease Contact Administrator',
                        onPressed: () {
                          printData("title", _controller.statusCodeResp.value);
                        },
                      ))
                : Obx(() => CustomMsgShow(
                      imagePath: 'assets/images/ic_no_internet.png',
                      buttonText: 'Retry',
                      msgText: Constants.networkTitleMsg,
                      additionalText: Constants.networkMsg,
                      onPressed: () {},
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
        ]));
  }

  Widget _machineNoDropdownFun() {
    isVehicleDisableDropdown = _controller.vehicleNoListFinal.length <= 1;

    if (isVehicleDisableDropdown) {
      _controller.vehicleNoDropdownID =
          _controller.vehicleNoListFinal.isNotEmpty ? _controller.vehicleNoListFinal.first.value : null;

      if (_controller.vehicleNoDropdownID.toString().isNotEmpty) {
        PreferenceUtils.setQueryMachineID(_controller.vehicleNoDropdownID.toString());
      }
    } else {
      PreferenceUtils.setQueryMachineID("");
    }

    if (mstrVehicleId.isNotEmpty && mstrVehicleName.isNotEmpty) {
      _controller.vehicleNoDropdownID =
          _controller.vehicleNoListFinal.firstWhere((item) => item.text == _controller.vehicleNoDropdownText).value;
      isVehicleDisableDropdown = true;
    }

    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        isDense: false,
        labelText: "${PreferenceUtils.getTitleName()} No",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
      hint: Text('Selected ${PreferenceUtils.getTitleName()} No',
          style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
      value: _controller.vehicleNoDropdownID,
      onChanged: isVehicleDisableDropdown
          ? null
          : (newValue) {
              setState(() {
                _controller.vehicleNoDropdownID = newValue!;

                final selectedItem = _controller.vehicleNoListFinal.firstWhere(
                  (item) => item.value == newValue,
                );

                if (selectedItem != null) {
                  _controller.vehicleNoDropdownText = selectedItem.text.toString();
                  setState(() {
                    _controller.isVehicleInfoSuccess = true;
                    _controller.isVehicleDetailsLoading = true;
                    _controller.tabController.index = 0;
                  });

                  Future.delayed(const Duration(seconds: 1), () {
                    setState(() {
                      _controller.isVehicleDetailsLoading = false;
                    });
                  });

                  _controller.fetchData(_controller.vehicleNoDropdownID.toString());
                  // _controller.fetchDataByMachineId(_controller.vehicleNoDropdownID.toString());
                }
              });
            },
      items: _controller.vehicleNoListFinal.map((data) {
        return DropdownMenuItem<String>(
          value: data.value,
          child: Text(data.text.toString(), style: const TextStyle(fontSize: 13, fontStyle: FontStyle.normal)),
        );
      }).toList(),
    );
  }

  // ignore: unused_element
  Widget _buildSiteInfoTabContent() {
    var item = _controller.craneQueryData.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Site Name', value: item.sitename, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Site Address 1',
                value: item.siteAddress1,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Site Address 2',
                value: item.siteAddress2,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Site Incharge',
                value: item.siteIncharge,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Supervisor', value: item.supervisor, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Operators', value: item.operator, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Helpers', value: item.helper, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineInfoTabContent() {
    var item = _controller.craneQueryData.value;
    var engine1 = item.isUpperEngine == true ? "Primary Engine" : '';
    var engine2 = item.isAuxillaryEngine == true ? "Secondary Engine" : '';

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Category',
                value: item.craneCategoryName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Registration No',
                value: item.craneRegistrationNumber,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Manufacturer',
                value: item.manufacturerName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(label: 'Name', value: item.name, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(label: 'Model', value: item.model, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Type of Ownership',
                value: item.typeOfOwnership,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'PO/Hired Date',
                value: item.poOrHiredDate,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Serial No', value: item.serialNo, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Chassis No', value: item.chassisNo, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Year of Manufacturing',
                value: item.yearOfManufacturing,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Engine Type',
                value: "$engine1, $engine2",
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Capacity', value: item.capacity, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Status', value: item.statusDesc, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Is Active',
                value: item.isActive ? 'Yes' : 'No',
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            const SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 200,
              width: double.infinity,
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: item.image.toString().isNotEmpty
                      ? NetworkImageHandler(imageUrl: item.image.toString(), fit: BoxFit.contain)
                      : const NetworkImageHandler(
                          imageUrl:
                              'https://t4.ftcdn.net/jpg/04/70/29/97/360_F_470299797_UD0eoVMMSUbHCcNJCdv2t8B2g1GVqYgs.jpg',
                          fit: BoxFit.contain)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpperEngineTabContent() {
    var item = _controller.craneQueryData.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Manufacturer Name',
                value: item.upperEngineManufacturerName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Model', value: item.upperEngineModel, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Serial No',
                value: item.upperEngineSerialNo,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'No Of Cylinder',
                value: item.upperEngineNoOfCylinder,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Opening HMR',
                value: item.upperEngineOpeningHMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Opening KMR',
                value: item.upperEngineOpeningKMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Standard LPH',
                value: item.upperEngineStandardLPH,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Standard LPK',
                value: item.upperEngineStandardLPK,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Last Reading HMR',
                value: item.upperEngineLastHMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Last Reading KMR',
                value: item.upperEngineLastKMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
          ],
        ),
      ),
    );
  }

  Widget _buildAuxiliaryEngineTabContent() {
    var item = _controller.craneQueryData.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Manufacturer Name',
                value: item.auxillaryEngineManufacturerName,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Model',
                value: item.auxillaryEngineModel,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Serial No',
                value: item.auxillaryEngineSerialNo,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'No Of Cylinder',
                value: item.auxillaryEngineNoOfCylinder,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Opening HMR',
                value: item.auxillaryEngineOpeningHMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Standard LPH',
                value: item.auxillaryEngineStandardLPH,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Last Reading HMR',
                value: item.auxillaryEngineLastHMR,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraCraneTabContent() {
    var item = _controller.craneQueryData.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Load Capacity',
                value: item.loadCapacity,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Main Boom Length',
                value: item.mainBoomLength,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Luffing Boom Length',
                value: item.luffingBoomLength,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Total Boom Length',
                value: item.totalBoomLength,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Boom Sections Qty',
                value: item.boomSectionsQty,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Wire Rope Make',
                value: item.wireRopeMake,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Wire Rope Capacity',
                value: item.wireRopeCapacity,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Wire Rope Length',
                value: item.wireRopeLength,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Counterweight Qty',
                value: item.counterweightQty,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Counterweight Weight',
                value: item.counterweightWeight,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Outrigger Span',
                value: item.outriggerSpan,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Total Axles', value: item.totalAxles, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Drive Axles', value: item.driveAxles, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Steering Axles',
                value: item.steeringAxles,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Tyre Size', value: item.tyreSize, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Transmission Manufacturer',
                value: item.transmissionManufacturer,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Transmission Model',
                value: item.transmissionModel,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Transmission Serial No',
                value: item.transmissionSerialNo,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTabContent() {
    var item = _controller.craneQueryData.value;
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomListRow(
                label: 'Status', value: item.statusDesc, labelFontSize: labelFontSize, valueFontSize: valueFontSize),
            CustomListRow(
                label: 'BreakDown Since',
                value: item.breakdownSince,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Active Ticket No',
                value: item.activeTicketNo,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Ticket Raised By',
                value: item.ticketRaisedBy,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Ticket Raise Date',
                value: item.ticketRaisedDate,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
            CustomListRow(
                label: 'Expected Resolution Dt',
                value: item.expectedResolutionDate,
                labelFontSize: labelFontSize,
                valueFontSize: valueFontSize),
          ],
        ),
      ),
    );
  }
}
