import 'package:fleet_management/utils/constants.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/app_utils.dart';
import '../vehicle_query/vehicle_query_view.dart';
import 'vehicle_details_view_controller.dart';

class VehicleDetailsViewScreen extends StatefulWidget {
  const VehicleDetailsViewScreen({super.key});

  @override
  State<VehicleDetailsViewScreen> createState() => _VehicleDetailsViewScreenState();
}

class _VehicleDetailsViewScreenState extends State<VehicleDetailsViewScreen> {
  final VehicleDetailsViewController _controller = Get.put(VehicleDetailsViewController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: Get.arguments?['Machine_StatusDesc'] ?? 'Vehicle Info',
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        return SafeArea(
          child: _controller.isLoading.value && _controller.vehicleNumberList.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _controller.vehicleNumberList.isEmpty
                  ? Center(
                      child: Text(_controller.statusCode == 0
                          ? Constants.timeOutMsg
                          : _controller.statusCode == 204
                              ? Constants.noDataMsg
                              : Constants.somethingWrongMsg),
                    )
                  : Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 23),
                      child: ListView.builder(
                          itemCount: _controller.vehicleNumberList.length,
                          itemBuilder: (context, index) {
                            return InkWell(
                                onTap: () {
                                  Get.to(() => const VehicleQueryViewScreen(), arguments: {
                                    'VehicleID': _controller.vehicleNumberList[index]['MstrCraneID'],
                                    'VehicleName': _controller.vehicleNumberList[index]['MstrCrane'],
                                  });
                                },

                                /*child: Card(
                              elevation: 5,
                              margin: const EdgeInsets.all(5.0),
                              child: ListTile(
                                title: Text(
                                    _controller.numberList[index]['MstrMachine']),
                                //subtitle: Text(_controller.numberList[index]['MstrMachine']),
                              ),
                            ),*/

                                child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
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
                                    child: ListTile(
                                      title: Text(
                                        _controller.vehicleNumberList[index]['MstrCrane'],
                                        style: TextStyle(color: PreferenceUtils.getIsTheme() ? Colors.black : Colors.black),
                                      ),
                                      //subtitle: Text(_controller.numberList[index]['MstrMachine']),
                                    )));
                          }),
                    ),
        );
      }),
    );
  }
}
