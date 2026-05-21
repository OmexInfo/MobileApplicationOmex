class InvoiceResponse {
  final int invoiceId;
  final String costingInvoicePrefix;
  final String invoiceNo;
  final String outwardDpNo;
  final String invoiceDate;
  final String billedTo;
  final int deliveryToId;
  final int billingToId;
  final String billedToName;
  final String billingToType;
  final int salePointId;
  final int saleManId;
  final int vehicleId;
  final String remarks;
  final String salePointName;
  final String salesManName;
  final String vehicleNo;
  final bool type;
  final int qty;
  final double amount;
  final bool status;
  final String outwardType;
  final String printUrl;
  final List<InvoiceItem> invoiceItems;
  final List<InvoiceSundryExpenses> invoiceSundryExpenses;

  InvoiceResponse({
    required this.invoiceId,
    required this.costingInvoicePrefix,
    required this.invoiceNo,
    required this.outwardDpNo,
    required this.invoiceDate,
    required this.billedTo,
    required this.deliveryToId,
    required this.billingToId,
    required this.billingToType,
    required this.billedToName,
    required this.salePointName,
    required this.salesManName,
    required this.vehicleNo,
    required this.salePointId,
    required this.saleManId,
    required this.vehicleId,
    required this.remarks,
    required this.type,
    required this.qty,
    required this.amount,
    required this.status,
    required this.outwardType,
    required this.printUrl,
    required this.invoiceItems,
    required this.invoiceSundryExpenses,
  });

  factory InvoiceResponse.fromJson(Map<String, dynamic> json) {
    final items = json['invoiceItems'] ?? [];
    final itemsSundryExpenses = json['invoiceSundryExpenses'] ?? [];

    // Helper: Safely parse to int (handles double, int, String, null)
    int parseInt(dynamic value, {int defaultValue = 0}) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is double) return value.toInt(); // e.g., 500.0 → 500
      if (value is String) return int.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    // Helper: Safely parse to double (handles int, double, String, null)
    double parseDouble(dynamic value, {double defaultValue = 0.0}) {
      if (value == null) return defaultValue;
      if (value is double) return value;
      if (value is int) return value.toDouble(); // e.g., 500 → 500.0
      if (value is String) return double.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    // Helper: Safely parse bool
    bool parseBool(dynamic value, {bool defaultValue = false}) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      if (value is int) return value != 0;
      return defaultValue;
    }

    return InvoiceResponse(
      invoiceId: parseInt(json['invoiceId']),
      costingInvoicePrefix: json['costingInvoicePrefix'] ?? '',
      invoiceNo: json['invoiceNo'] ?? '',
      outwardDpNo: json['outwardDpNo'] ?? '',
      invoiceDate: json['invoiceDate'] ?? '',
      billedTo: json['billedTo'] ?? '',
      deliveryToId: parseInt(json['deliveryToId']),
      billingToId: parseInt(json['billingToId']),
      billedToName: json['billedToName'] ?? '',
      salePointName: json['salePointName'] ?? '',
      salesManName: json['salesManName'] ?? '',
      vehicleNo: json['vehicleNo'] ?? '',
      //salePointName: json['salePointName'] ?? '',
      //       salesManName: json['salesManName'] ?? '',
      //       vehicleNo: json['vehicleNo'] ?? '',
      billingToType: json['billingToType'] ?? '',
      salePointId: parseInt(json['salePointId']),
      saleManId: parseInt(json['salesManId']),
      vehicleId: parseInt(json['gatepassId']),
      remarks: json['remarks'] ?? '',
      type: parseBool(json['type']),
      qty: parseInt(json['qty']), // Now handles double (e.g., 500.0 → 500)
      amount: parseDouble(json['amount']),
      status: parseBool(json['status']),
      outwardType: json['outwardType'] ?? '',
      printUrl: json['printUrl'] ?? '',
      invoiceItems: List<InvoiceItem>.from(
        items.map((item) => InvoiceItem.fromJson(item as Map<String, dynamic>)),
      ),
      invoiceSundryExpenses: List<InvoiceSundryExpenses>.from(
        itemsSundryExpenses.map(
          (item) => InvoiceSundryExpenses.fromJson(item as Map<String, dynamic>),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'invoiceId': invoiceId,
      'costingInvoicePrefix': costingInvoicePrefix,
      'invoiceNo': invoiceNo,
      'outwardDpNo': outwardDpNo,
      'invoiceDate': invoiceDate,
      'billedTo': billedTo,
      'deliveryToId': deliveryToId,
      'billingToId': billingToId,
      'billingToType': billingToType,
      'billedToName': billedToName,
      'salePointId': salePointId,
      'salesManId': saleManId,
      'gatepassId': vehicleId,
      'remarks': remarks,
      'type': type,
      'qty': qty,
      'amount': amount,
      'status': status,
      'outwardType': outwardType,
      'printUrl': printUrl,
      'invoiceItems': invoiceItems.map((e) => e.toJson()).toList(),
      'invoiceSundryExpenses': invoiceSundryExpenses.map((e) => e.toJson()).toList(),
    };
  }
}

class InvoiceItem {
  final int itemId;
  final String itemName;
  final String originName;
  final int originId;
  final double guidePrice;
  final String stockType;
  final String count;
  final String uom;
  final String brandName;
  final int brandId;
  final String condition;
  final int conditionId;
  final int qty;
  final double price;
  final String tax;
  final double amount;
  final String image;

  InvoiceItem({
    required this.itemId,
    required this.itemName,
    required this.originName,
    required this.originId,
    required this.guidePrice,
    required this.stockType,
    required this.count,
    required this.uom,
    required this.brandName,
    required this.brandId,
    required this.condition,
    required this.conditionId,
    required this.qty,
    required this.price,
    required this.tax,
    required this.amount,
    required this.image,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    // Reuse the same helpers (copy them here or make a shared utility class)
    int parseInt(dynamic value, {int defaultValue = 0}) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    double parseDouble(dynamic value, {double defaultValue = 0.0}) {
      if (value == null) return defaultValue;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    return InvoiceItem(
      itemId: parseInt(json['itemId']), // Fixed: No more ?? '' (was a bug)
      itemName: json['itemName'] ?? '',
      originName: json['originName'] ?? '',
      originId: parseInt(json['originId']), // Fixed: No more ?? ''
      guidePrice: parseDouble(json['guidePrice']),
      stockType: json['stockType'] ?? '',
      count: json['count'] ?? '',
      uom: json['uom'] ?? '',
      brandName: json['brandName'] ?? '',
      brandId: parseInt(json['brandId']),
      condition: json['condition'] ?? '',
      conditionId: parseInt(json['conditionId']),
      qty: parseInt(json['qty']), // Now handles double (e.g., 500.0 → 500)
      price: parseDouble(json['price']),
      tax: json['tax'] ?? '',
      amount: parseDouble(json['amount']),
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'originName': originName,
      'originId': originId,
      'guidePrice': guidePrice,
      'stockType': stockType,
      'count': count,
      'uom': uom,
      'brandName': brandName,
      'brandId': brandId,
      'condition': condition,
      'conditionId': conditionId,
      'qty': qty,
      'price': price,
      'tax': tax,
      'amount': amount,
      'image': image,
    };
  }
}

class InvoiceSundryExpenses {
  int? costingInvoiceExpensesId;
  int? accountTypeId;
  String? accountType;
  double? amount;
  String? tax;
  double? totalAmount;
  String? sundryType;
  String? sundryRateType;
  double? rate; // Already double? – handles int/double
  int? taxId;
  String? calculatedOn;
  bool? ledgerMapping;
  bool? tdsApplicable;
  int? tdsMasterId;
  double? individualPer;
  String? hsnCode;
  String? tds;

  InvoiceSundryExpenses({
    this.costingInvoiceExpensesId,
    this.accountTypeId,
    this.accountType,
    this.amount,
    this.tax,
    this.taxId,
    this.totalAmount,
    this.sundryType,
    this.sundryRateType,
    this.rate,
    this.calculatedOn,
    this.ledgerMapping,
    this.tdsApplicable,
    this.tdsMasterId,
    this.individualPer,
    this.hsnCode,
    this.tds,
  });

  factory InvoiceSundryExpenses.fromJson(Map<String, dynamic> json) {
    // Use factory for better pattern (replaces your method-style constructor)
    int? parseInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    bool? parseBool(dynamic value) {
      if (value == null) return null;
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      if (value is int) return value != 0;
      return null;
    }

    return InvoiceSundryExpenses(
      costingInvoiceExpensesId: parseInt(json['costingInvoiceExpensesId']),
      accountTypeId: parseInt(json['accountTypeId']),
      accountType: json['accountType'],
      amount: parseDouble(json['amount']),
      tax: json['tax'],
      taxId: parseInt(json['taxId']),
      totalAmount: parseDouble(json['totalAmount']),
      sundryType: json['sundryType'],
      sundryRateType: json['sundryRateType'],
      rate: parseDouble(json['rate']), // Handles int (e.g., 0 → 0.0) or double
      calculatedOn: json['calculatedOn'],
      ledgerMapping: parseBool(json['ledgerMapping']),
      tdsApplicable: parseBool(json['tdsApplicable']),
      tdsMasterId: parseInt(json['tdsMasterId']),
      individualPer: parseDouble(json['individualPer']),
      hsnCode: json['hsnCode'],
      tds: json['tds'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['costingInvoiceExpensesId'] = this.costingInvoiceExpensesId;
    data['accountTypeId'] = this.accountTypeId;
    data['accountType'] = this.accountType;
    data['amount'] = this.amount;
    data['tax'] = this.tax;
    data['taxId'] = this.taxId;
    data['totalAmount'] = this.totalAmount;
    data['sundryType'] = this.sundryType;
    data['sundryRateType'] = this.sundryRateType;
    data['rate'] = this.rate;
    data['calculatedOn'] = this.calculatedOn;
    data['ledgerMapping'] = this.ledgerMapping;
    data['tdsApplicable'] = this.tdsApplicable;
    data['tdsMasterId'] = this.tdsMasterId;
    data['individualPer'] = this.individualPer;
    data['hsnCode'] = this.hsnCode;
    data['tds'] = this.tds;
    return data;
  }
}
