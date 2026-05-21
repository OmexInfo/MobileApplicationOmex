import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';
import 'package:seabird_cargo_terminals/app/modules/container_tracking/controllers/container_tracking_controller.dart';
import 'package:seabird_cargo_terminals/app/modules/container_tracking/models/loaded_container_detail.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';

import '../../../core/network/endpoints.dart';
import '../../../widgets/custom_row.dart';
import '../models/container_tracking_model.dart';

class ContainerTrackingView extends StatelessWidget {
  final ContainerTrackingController controller = ContainerTrackingController();

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Padding(
        padding: const EdgeInsets.all(3.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard(title: "Container Type", top: 0, children: [
                Obx(() {
                  // Ensure the initial value is either "Empty" or "Loaded"
                  if (controller.containerType.value.isEmpty) {
                    controller.containerType.value = "Empty";
                  }

                  return SizedBox(
                    width: double.infinity,
                    child: CupertinoSegmentedControl<String>(
                      groupValue: controller.containerType.value,
                      borderColor: ColorConfig.darkColor,
                      selectedColor: ColorConfig.lightPrimaryColor,
                      unselectedColor: ColorConfig.white,
                      pressedColor: Colors.transparent,
                      children: {
                        "Empty": _buildSegment("Empty", Icons.inbox, controller.containerType.value == "Empty"),
                        "Loaded": _buildSegment("Loaded", Icons.local_shipping, controller.containerType.value == "Loaded"),
                      },
                      onValueChanged: (value) {
                        controller.containerType.value = value;
                        _resetSelection();
                      },
                    ),
                  );
                }),
              ]),
              Obx(() => controller.containerType.value == "Loaded"
                  ? _buildCard(title: "Cycle", children: [
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("Import", style: TextStyle(fontSize: 15))),
                              value: "Import",
                              groupValue: controller.loadedType.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearOnCycleSelection(value!);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("Export", style: TextStyle(fontSize: 15))),
                              value: "Export",
                              groupValue: controller.loadedType.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearOnCycleSelection(value!);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("Domestic", style: TextStyle(fontSize: 15))),
                              value: "Domestic",
                              groupValue: controller.loadedType.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearOnCycleSelection(value!);
                              },
                            ),
                          ),
                        ],
                      ),
                    ])
                  : SizedBox()),
              Obx(() => controller.containerType.value == "Empty"
                  ? _buildCard(title: "In / Out Container", children: [
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("In Container", style: TextStyle(fontSize: 15))),
                              value: "In Container",
                              groupValue: controller.inOutContainer.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearEmptyInOutSelection(value!);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("Out Container", style: TextStyle(fontSize: 15))),
                              value: "Out Container",
                              groupValue: controller.inOutContainer.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearEmptyInOutSelection(value!);
                              },
                            ),
                          ),
                        ],
                      ),
                    ])
                  : SizedBox()),
              Obx(() {
                if (controller.cycleType.value.isNotEmpty) {
                  var searchTypeText = controller.cycleType.value == "Import" ? "BOE Number" : "Invoice Number";
                  return _buildCard(
                    title: "Search",
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text("Container Number", style: TextStyle(fontSize: 15))),
                              value: "Container Number",
                              groupValue: controller.searchBy.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearSearchSelection(value!);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: Transform.translate(offset: Offset(-10, 0), child: Text(searchTypeText, style: TextStyle(fontSize: 15))),
                              value: searchTypeText,
                              groupValue: controller.searchBy.value,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              activeColor: Colors.blue,
                              visualDensity: VisualDensity.compact,
                              onChanged: (value) {
                                clearSearchSelection(value!);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                return SizedBox();
              }),
              Obx(() {
                if (controller.inOutContainer.value.isNotEmpty || controller.searchBy.value.isNotEmpty) {
                  return _buildCard(children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          onChanged: (str) {
                            var isContOut = controller.inOutContainer.value == "Out Container";
                            if (controller.inOutContainer.value.isNotEmpty) {
                              controller.fetchEmptyContainers(str, isContOut);
                            } else {
                              if (controller.searchBy.value == "Container Number") {
                                controller.fetchLoadedContainers(str, isContOut, loadedContainerList);
                              } else {
                                controller.fetchLoadedContainers(str, isContOut, loadedInvoiceNoList);
                              }
                            }
                          },
                          controller: controller.searchController,
                          decoration: InputDecoration(
                            labelStyle: TextStyle(color: ColorConfig.darkColor),
                            labelText: ((controller.searchBy.value == "Container Number") || controller.inOutContainer.value.isNotEmpty)
                                ? "Enter Container Number"
                                : "Enter ${controller.searchBy.value}",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: ColorConfig.darkColor)),
                            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: ColorConfig.darkColor)),
                          ),
                        ),
                        Obx(() {
                          if (controller.isLoading.value) {
                            return Center(child: CircularProgressIndicator());
                          }
                          if (controller.emptyContainers.isNotEmpty) {
                            return Container(
                              height: 200,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ColorConfig.darkColor),
                              ),
                              child: ListView.builder(
                                itemCount: controller.emptyContainers.length,
                                itemBuilder: (context, index) {
                                  var item = controller.emptyContainers[index];
                                  return Material(
                                    color: index % 2 == 0 ? ColorConfig.white : ColorConfig.cardBackGround,
                                    shadowColor: ColorConfig.black,
                                    child: InkWell(
                                      onTap: () {
                                        print(item.value);
                                        controller.searchController.text = item.text;
                                        controller.selectedContainerId.value = item.value;
                                        controller.emptyContainers.clear();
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
                        SizedBox(height: 5),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              backgroundColor: ColorConfig.lightPrimaryColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              FocusScope.of(context).unfocus();
                              controller.isSearchClicked.value = true;
                              /* if (controller.emptyContainers.isEmpty) {
                                CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please enter valid ${controller.searchBy.value.toLowerCase()}");
                              } else */
                              if (controller.selectedContainerId.value == 0) {
                                CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please enter ${controller.searchBy.value.toLowerCase()}");
                                return;
                              } else {
                                if (controller.inOutContainer.value.isNotEmpty) {
                                  controller.fetchEmptyContainerDetails(controller.inOutContainer.value == "Out Container");
                                } else {
                                  controller.fetchLoadedContainerDetails(controller.searchBy.value == "Container Number");
                                }
                              }
                            },
                            child: Text("Search", style: TextStyle(fontSize: 16, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ]);
                }
                return SizedBox();
              }),
              Obx(() {
                if (controller.emptyContainerResults.isNotEmpty) {
                  return ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.emptyContainerResults.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) => _buildSearchResultCard(controller.emptyContainerResults[index]));
                } else if (controller.loadedContainerResults.isNotEmpty) {
                  return ListView.builder(
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.loadedContainerResults.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) => _buildLoadedContainer(controller.loadedContainerResults[index]));
                }
                return SizedBox();
              }),
            ],
          ),
        ),
      ),
     /* Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CustomProgressDialog());
        } else {
          return const SizedBox.shrink();
        }
      }),*/

    ]);
  }

  Widget _buildSegment(String text, IconData icon, bool isSelected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? ColorConfig.lightPrimaryColor : ColorConfig.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: isSelected ? Colors.white : ColorConfig.lightPrimaryColor),
          SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: isSelected ? ColorConfig.white : ColorConfig.lightPrimaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResultCard(ContainerTrackingData item) {
    return Card(
      elevation: 3,
      color: ColorConfig.cardBackGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.5, // Adjust opacity for better visibility
            child: Image.asset(
              'assets/images/img_empty_cont.webp',
              fit: BoxFit.contain, // Ensure the image covers the entire area
            ).paddingAll(25),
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
              CustomRow(title: "Container NO:", value: item.containerNo),
              CustomRow(title: "Size:", value: item.size),
              CustomRow(title: "Type:", value: item.type),
              CustomRow(title: "WO Date:", value: item.woDate),
              CustomRow(title: controller.inOutContainer.value == "Out Container" ? "Gate Out Date:" : "Gate In Date:", value: item.gateInOutDate),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildLoadedContainer(LoadedContainerData item) {
    return Card(
      elevation: 3,
      color: ColorConfig.cardBackGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.5, // Adjust opacity for better visibility
              child: Image.asset(
                'assets/images/img_loaded_cont.webp',
                fit: BoxFit.contain, // Ensure the image covers the entire area
              ).paddingAll(35),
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
                CustomRow(title: "Container No:", value: item.containerNo),
                CustomRow(title: "Size:", value: item.size),
                CustomRow(title: "Type:", value: item.type),
                CustomRow(title: "Cargo Type:", value: item.cargoType),
                Visibility(visible: controller.loadedType.value != "Export", child: CustomRow(title: "Gate In Date:", value: item.gateInDate)),

                //import and domestic hoy tyare deStuff
                //export hoy tyare stuff
                CustomRow(title: controller.loadedType.value == "Export" ? "Stuff Date:" : "DeStuff Date:", value: item.destuffStuffDate),
                CustomRow(title: controller.loadedType.value == "Export" ? "Gate Out Date:" : "Loaded Out Date:", value: item.gateOutDate ?? "N/A"),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  void _resetSelection() {
    controller.loadedType.value = "";
    controller.cycleType.value = "";
    controller.searchBy.value = "";
    controller.inOutContainer.value = '';

    controller.searchController.clear();
    controller.emptyContainers.clear();
    controller.emptyContainerResults.clear();
    controller.loadedContainerResults.clear();

    controller.isSearchClicked.value = false;

    controller.selectedContainerId.value = 0;
  }

  Widget _buildCard({required List<Widget> children, String? title, double top = 12}) {
    return Card(
      elevation: 3,
      color: ColorConfig.cardBackGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.only(left: 10, right: 10, top: top, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Center(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ColorConfig.black))),
              SizedBox(height: 5),
            ],
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required String title,
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return _buildCard(title: title, children: [
      DropdownButtonFormField<String>(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: ColorConfig.lightPrimaryColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: ColorConfig.secondaryColor, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: ColorConfig.accentColor, width: 2),
          ),
        ),
        value: value?.isEmpty ?? true ? null : value,
        hint: Text(hint),
        items: items,
        onChanged: onChanged,
      ),
    ]);
  }

  void clearEmptyInOutSelection(String value) {
    controller.searchController.text = '';

    controller.emptyContainers.clear();
    controller.emptyContainerResults.clear();

    controller.inOutContainer.value = value;
  }

  void clearSearchSelection(String value) {
    controller.searchController.text = '';

    controller.emptyContainers.clear();
    controller.loadedContainerResults.clear();

    controller.searchBy.value = value;
  }

  void clearOnCycleSelection(String value) {
    controller.searchBy.value = '';
    controller.searchController.text = '';

    controller.loadedContainerResults.clear();
    controller.emptyContainerResults.clear();

    controller.selectedContainerId.value = 0;

    controller.loadedType.value = value;
    controller.cycleType.value = value;
  }
}
