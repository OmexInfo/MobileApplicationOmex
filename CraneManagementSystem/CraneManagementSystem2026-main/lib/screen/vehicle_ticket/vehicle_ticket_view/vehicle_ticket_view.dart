import 'package:fleet_management/screen/vehicle_ticket/vehicle_ticket_view/vehicle_ticket_view_controller.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:fleet_management/widget/custom_app_bar.dart';
import 'package:fleet_management/widget/custom_list_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/app_utils.dart';

class VehicleTicketViewScreen extends StatefulWidget {
  const VehicleTicketViewScreen({super.key});

  @override
  State<VehicleTicketViewScreen> createState() => _VehicleTicketViewScreenState();
}

class _VehicleTicketViewScreenState extends State<VehicleTicketViewScreen> {
  final VehicleTicketViewController _controller = Get.put(VehicleTicketViewController());

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {},
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'View ${PreferenceUtils.getTitleName()} Ticket',
        ),
        body: Obx(() {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomListRow(label: '${PreferenceUtils.getTitleName()} Ticket No', value: _controller.vehicleNo.value),
                CustomListRow(label: 'Date', value: _controller.date.value),
                CustomListRow(label: 'User', value: _controller.user.value),
                CustomListRow(label: 'Site Name', value: _controller.siteName.value),
                CustomListRow(label: '${PreferenceUtils.getTitleName()} No', value: _controller.vehicleName.value),
                CustomListRow(label: 'Ticket Type', value: _controller.ticketType.value),
                CustomListRow(label: 'Ticket Header', value: _controller.ticketHeader.value),
                CustomListRow(label: 'Ticket Description', value: _controller.ticketDec.value),
                CustomListRow(label: 'Assign To', value: _controller.assignTo.value),
                CustomListRow(label: 'Priority', value: _controller.priority.value),
                Divider(
                  thickness: 1,
                  color: Theme.of(context).primaryColor,
                ),
                Text(
                  '${PreferenceUtils.getTitleName()} Ticket Details',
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
                Expanded(
                  child: _controller.isLoading.value && _controller.lstAddCheckList.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : _controller.lstAddCheckList.isEmpty
                          ? const Center(
                              child: Text('No record found'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const AlwaysScrollableScrollPhysics(),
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
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _listUI(int index) {
    return Column(
      children: [
        CustomListRow(label: 'CheckListName', value: _controller.lstAddCheckList[index]['CheckListItem'] ?? ""),
        CustomListRow(label: 'Notes', value: _controller.lstAddCheckList[index]['Note'] ?? ""),
      ],
    );
  }
}
