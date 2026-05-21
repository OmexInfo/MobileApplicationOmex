import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/preference_utils.dart';
import '../../../config/color_config.dart';
import '../../../widgets/custom_progress_dialog.dart';
import '../../../widgets/custom_row.dart';
import '../../../widgets/custom_snackbar.dart';
import '../controllers/gp_confirmation_controller.dart';
import '../models/gp_confirmation_truck_model.dart';

class GPConfirmationView extends StatelessWidget {
  GPConfirmationView({super.key});

  final GPConfirmationController controller = Get.put(GPConfirmationController());

  @override
  Widget build(BuildContext context) {
    var isExpanded = false.obs;
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Card(
                      color: ColorConfig.cardBackGround,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: ExpansionTile(
                        key: UniqueKey(),
                        initiallyExpanded: isExpanded.value,
                        onExpansionChanged: (expanded) {
                          isExpanded.value = expanded;
                        },
                        title: Text(controller.selectedConfirmationText.value, style: const TextStyle(fontWeight: FontWeight.bold)),
                        children:
                            controller.confirmationTypesList.map((type) {
                              bool isSelected = type.text == controller.selectedConfirmationText.value;
                              return ListTile(
                                title: Text(
                                  type.text,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? ColorConfig.darkPrimaryColor : Colors.black,
                                  ),
                                ),
                                tileColor: isSelected ? Colors.blue.withOpacity(0.2) : Colors.transparent,
                                onTap: () {
                                  isExpanded.value = false;
                                  controller.selectedConfirmationText.value = type.text;
                                  controller.selectedConfirmationId.value = type.value;
                                  if (!PreferenceUtils.getLoginIsSearchFromWeb() /*Changes Done 2 */ ) {
                                    controller.fetchTruckNumber();
                                  }
                                  _resetValues();
                                  Get.back();
                                },
                              );
                            }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: SizedBox(
                          height: 50,
                          child: TextField(
                            onChanged: (text) {
                              if (PreferenceUtils.getLoginIsSearchFromWeb() /*Changes Done 3*/ ) {
                                controller.fetchTruckNumber();
                              } else {
                                controller.filteredTruckNumberList.assignAll(
                                  controller.truckNumberList.where((truck) => truck.text.toLowerCase().contains(text.toLowerCase())).toList(),
                                );
                              }
                              controller.truckDetailsList.clear();
                            },
                            controller: controller.truckNumberController,
                            decoration: InputDecoration(
                              labelText: "Enter Truck Number",
                              labelStyle: const TextStyle(color: ColorConfig.black),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: ColorConfig.darkColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: ColorConfig.darkColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              if (controller.truckNumberController.text.isNotEmpty) {
                                FocusScope.of(context).unfocus();
                                controller.fetchTruckDetails();
                              } else {
                                if (controller.selectedConfirmationId.value == 0) {
                                  CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select confirmation type");
                                  return;
                                } else {
                                  CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select truck number");
                                  return;
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: Text("Go"),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }
                    var list = PreferenceUtils.getLoginIsSearchFromWeb() /*Changes 4 */ ? controller.truckNumberList : controller.filteredTruckNumberList;
                    if (list.isNotEmpty) {
                      return Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: ColorConfig.darkColor),
                        ),
                        child: ListView.builder(
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            var item = list[index];
                            return Material(
                              color: index % 2 == 0 ? ColorConfig.white : ColorConfig.cardBackGround,
                              shadowColor: ColorConfig.black,
                              child: InkWell(
                                onTap: () {
                                  print(item.value);
                                  controller.truckNumberController.text = item.text;
                                  controller.selectedTruckId.value = item.value;
                                  // controller.truckNumberList.clear();
                                  controller.filteredTruckNumberList.clear();
                                },
                                child: Text(
                                  item.text,
                                  style: TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: ColorConfig.darkColor),
                                ).paddingAll(8),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return SizedBox();
                  }),
                  SizedBox(height: 15),
                  Obx(
                    () => ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.truckDetailsList.length,
                      itemBuilder: (context, index) {
                        final confirmation = controller.truckDetailsList[index];
                        return _buildSearchResultCard(confirmation, context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CustomProgressDialog());
            } else {
              return const SizedBox.shrink();
            }
          }),
        ],
      ),
    );
  }

  Widget _buildSearchResultCard(TruckData data, BuildContext context) {
    return Card(
      elevation: 3,
      color: ColorConfig.cardBackGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomRow(title: "Transporter", value: data.transporter),
            CustomRow(title: "Gate Pass Date", value: data.gatePassDate),
            CustomRow(title: "Driver", value: data.driverName),
            CustomRow(title: "License No", value: data.licenceNumber),
            Visibility(visible: data.fromLocation.isNotEmpty, child: CustomRow(title: "From Location", value: data.fromLocation)),
            Visibility(visible: data.billingParty.isNotEmpty, child: CustomRow(title: "Billing Party", value: data.billingParty)),
            Visibility(visible: data.cargoDesc.isNotEmpty, child: CustomRow(title: "Cargo", value: data.cargoDesc)),
            Visibility(visible: data.toLocation.isNotEmpty, child: CustomRow(title: "To", value: data.toLocation)),
            Visibility(visible: data.cycle.isNotEmpty, child: CustomRow(title: "Cycle", value: data.cycle)),
            Visibility(visible: data.category.isNotEmpty, child: CustomRow(title: "Category", value: data.category)),
            Visibility(visible: data.type.isNotEmpty, child: CustomRow(title: "Type", value: data.type)),
            SizedBox(height: 10),
            SizedBox(
              height: 85,
              child: Obx(
                () => TextField(
                  controller: controller.remarksController,
                  maxLines: 1,
                  onChanged: (text) {
                    if (text.isEmpty) {
                      controller.remarksError.value = 'Please enter remarks...';
                    } else {
                      controller.remarksError.value = '';
                    }
                  },
                  decoration: InputDecoration(
                    errorText: controller.remarksError.value,
                    labelText: "Enter Remarks",
                    labelStyle: const TextStyle(color: ColorConfig.black, fontWeight: FontWeight.bold),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: ColorConfig.darkColor)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: ColorConfig.darkColor)),
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),
            controller.containerDetailsList.isNotEmpty
                ? Obx(
                  () => ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: controller.containerDetailsList.length,
                    itemBuilder: (context, index) {
                      final confirmation = controller.containerDetailsList[index];
                      return _buildSearchContainerCard(confirmation);
                    },
                  ),
                )
                : SizedBox(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (controller.remarksController.text.isEmpty) {
                    controller.remarksError.value = "Please enter remarks...";
                    CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please enter remarks");
                    return;
                  }
                  FocusScope.of(context).unfocus();

                  controller.updateGetPassConfirmation();
                },
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: Text("Confirm"),
              ).marginOnly(top: 5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchContainerCard(ContainerData data) {
    return Center(
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.5, // Adjust opacity for better visibility
              child: Image.asset(
                'assets/images/ic_container.webp',
                fit: BoxFit.contain, // Ensure the image covers the entire area
              ).paddingAll(15),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 5), // Adds spacing between items
            padding: const EdgeInsets.only(left: 15, right: 15, top: 5, bottom: 5), // Padding inside the container
            decoration: BoxDecoration(
              color: ColorConfig.cardBackGround.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8), // Rounded corners
              border: Border.all(color: Colors.blue, width: 1), // Border color and width
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2), // Shadow position
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    "Container No : ${data.containerNo}",
                    style: TextStyle(color: ColorConfig.black, fontWeight: FontWeight.bold),
                  ).marginAll(2).paddingAll(2),
                ),
                Container(height: 1, width: double.infinity, color: ColorConfig.gray),
                CustomRow(title: "Size", value: data.size),
                Container(height: 0.5, width: double.infinity, color: ColorConfig.gray),
                CustomRow(title: "Type", value: data.type),
                Visibility(
                  visible: !controller.hideFieldList.contains("cargo_type"),
                  child: Column(
                    children: [
                      Container(height: 0.5, width: double.infinity, color: ColorConfig.gray),
                      CustomRow(title: "Cargo Type", value: data.cargoType),
                    ],
                  ),
                ),
                Container(height: 0.5, width: double.infinity, color: ColorConfig.gray),
                CustomRow(title: "Billing Party", value: data.billingParty),
                Container(height: 0.5, width: double.infinity, color: ColorConfig.gray),
                Visibility(visible: !controller.hideFieldList.contains("cargo"), child: CustomRow(title: "Cargo", value: data.cargo)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _resetValues() {
    controller.truckNumberList.clear();
    controller.containerDetailsList.clear();
    controller.truckDetailsList.clear();
    controller.selectedTruckId.value = 0;
    controller.truckNumberController.clear();
    controller.filteredTruckNumberList.clear();
  }
}
