import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suri_agro_fresh/model/existing_invoice.dart';

import '../controller/invoice_selection_controller.dart';

class SelectInvoiceScreen extends StatefulWidget {
  final List<String> argList;

  const SelectInvoiceScreen({super.key, required this.argList});

  @override
  State<SelectInvoiceScreen> createState() => _SelectInvoiceScreenState();
}

class _SelectInvoiceScreenState extends State<SelectInvoiceScreen> {
  final InvoiceSelectionController _controller = Get.put(InvoiceSelectionController());
  String? _selectedInvoiceId;
  ExistingInvoice? _selectedInvoiceDetails;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchInvoices(isInitialLoad: true).then((_) {
        if (_controller.invoices.isNotEmpty) {
          setState(() {
            _selectedInvoiceId = _controller.invoices.first.costingInvoiceId.toString();
            _selectedInvoiceDetails = _controller.invoices.first;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Invoice')),
      body: Obx(() {
        if (_controller.isLoading && _controller.invoices.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.error != null && _controller.invoices.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${_controller.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => _controller.refreshInvoices(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (_controller.invoices.isEmpty) {
          return const Center(child: Text('No invoices found. Please create a new invoice first.'));
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose an existing invoice:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedInvoiceId,
                hint: const Text('Select an Invoice'),
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                items: _controller.invoices.map((invoice) {
                  return DropdownMenuItem<String>(
                    value: invoice.costingInvoiceId.toString(),
                    child: Text('${invoice.costingInvoiceNo} '),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedInvoiceId = newValue;
                    _selectedInvoiceDetails = _controller.invoices.firstWhere(
                      (invoice) => invoice.costingInvoiceId.toString() == newValue,
                    );
                  });
                },
              ),
              const SizedBox(height: 20),
              if (_selectedInvoiceDetails != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: Card(
                    elevation: 2,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected Invoice Details:',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text('Invoice ID: ${_selectedInvoiceDetails!.costingInvoiceId}'),
                          Text('Invoice Number: ${_selectedInvoiceDetails!.costingInvoiceNo}'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity,
                child: Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Item Details', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 10),
                        Text('Item Name: ${widget.argList[0]}'),
                        Text('Quantity: ${widget.argList[1]}'),
                        Text('Unit Price: ${widget.argList[2]}'),
                        Text('Count: ${widget.argList[3]}'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedInvoiceId != null
                      ? () {
                          Get.back(result: _selectedInvoiceId);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Confirm Selection'),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
