import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:seabird_cargo_terminals/app/config/color_config.dart';
import 'package:seabird_cargo_terminals/app/modules/gp_download/models/gp_download_by_invoice_model.dart';
import 'package:seabird_cargo_terminals/app/widgets/custom_snackbar.dart';

import '../../../../utils/preference_utils.dart';
import '../../../widgets/custom_progress_dialog.dart';
import '../../../widgets/custom_row.dart';
import '../controllers/gp_download_controller.dart';

class GpDownloadView extends StatelessWidget {
  GpDownloadView({super.key});

  final GPDownloadController controller = Get.put(GPDownloadController());

  @override
  Widget build(BuildContext context) {
    var isExpanded = false.obs;
    return Scaffold(
      body: Stack(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Card(
                      color: ColorConfig.cardBackGround,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ExpansionTile(
                        key: UniqueKey(),
                        initiallyExpanded: isExpanded.value,
                        onExpansionChanged: (expanded) {
                          isExpanded.value = expanded;
                        },
                        title: Text(
                          controller.selectedDownload.value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        children: controller.downloadTypesList.map((type) {
                          bool isSelected = type.text == controller.selectedDownload.value;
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
                              controller.selectedDownload.value = type.text.toString();
                              controller.selectedDownloadId.value = type.value;
                              controller.filteredTruckNumberList.clear();
                              controller.truckNumberController.clear();
                              if (!PreferenceUtils.getLoginIsSearchFromWeb() /*Changes 5*/) {
                                controller.fetchInvoiceNumber();
                              }
                              isExpanded.value = false;
                              _resetValues();
                              Get.back();
                            },
                          );
                        }).toList(),
                      ),
                    )),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 50,
                        child: TextField(
                          onChanged: (text) {
                            if (PreferenceUtils.getLoginIsSearchFromWeb() /*Changes 6 */) {
                              controller.fetchInvoiceNumber();
                            } else {
                              controller.filteredTruckNumberList.assignAll(
                                controller.invoiceList.where((truck) => truck.text.toLowerCase().contains(text.toLowerCase())).toList(),
                              );
                            }
                            controller.invoiceDetailsList.clear();
                          },
                          controller: controller.truckNumberController,
                          decoration: InputDecoration(
                            labelText: "Enter Gate Pass Number",
                            labelStyle: const TextStyle(color: ColorConfig.black),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            enabledBorder:
                                OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: ColorConfig.darkColor)),
                            focusedBorder:
                                OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: ColorConfig.darkColor)),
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
                                controller.fetchInvoiceDetails();
                                controller.selectedInvoiceId.value = 0;
                              } else {
                                if (controller.selectedDownloadId.value == 0) {
                                  CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please select download type.");
                                  return;
                                } else {
                                  CustomSnackBarHelper.showGetXCustomSnackBar(message: "Please enter invoice number.");
                                  return;
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: Text("Go")),
                      ),
                    ),
                  ],
                ),
                Obx(() {
                  var list = PreferenceUtils.getLoginIsSearchFromWeb() /*Changes 7 */ ? controller.invoiceList : controller.filteredTruckNumberList;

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
                                print("jd0881");
                                print(item.value);
                                controller.truckNumberController.text = item.text;
                                controller.selectedInvoiceId.value = item.value;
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
                SizedBox(
                  height: 15,
                ),
                Obx(() => ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller.invoiceDetailsList.length,
                      itemBuilder: (context, index) {
                        final confirmation = controller.invoiceDetailsList[index];
                        return _buildSearchResultCard(confirmation);
                      },
                    ))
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
      ]),
    );
  }

  Widget _buildSearchResultCard(GpDownloadByInvoiceData confirmation) {
    return Card(
      elevation: 3,
      color: ColorConfig.cardBackGround,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Stack(children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.5,
            child: Image.asset(
              'assets/images/img_invoice.webp',
              fit: BoxFit.contain,
            ).paddingAll(35),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 5),
          padding: const EdgeInsets.only(left: 15, right: 15, top: 5, bottom: 5),
          decoration: BoxDecoration(
            color: ColorConfig.cardBackGround.withOpacity(0.7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomRow(title: "Truck No.", value: confirmation.truckNo),
              CustomRow(title: "Transporter", value: confirmation.transporter),
              CustomRow(title: "Driver", value: confirmation.driver),
              CustomRow(title: "License No", value: confirmation.licenceNo),
              CustomRow(title: "Mobile No.", value: confirmation.mobileNo),
              CustomRow(title: "Gate Pass Date", value: confirmation.gatePassDate),
              Container(
                width: double.infinity,
                child: ElevatedButton(
                        onPressed: () {
                          controller.downloadFile(confirmation.gatePassPrintPath);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text("Download"))
                    .marginOnly(top: 5),
              )
            ],
          ),
        ),
      ]),
    );
  }

  void _resetValues() {
    controller.invoiceDetailsList.clear();
    controller.invoiceList.clear();
    controller.truckNumberController.clear();
  }
}
