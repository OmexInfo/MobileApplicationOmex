class SalesInvoiceRequest {
  final String unitCode;
  final String userId;
  final String orderDate;
  final String deliveryDate;
  final String deliveryToId;
  final String billingToId;
  final String billingToType;
  final String salesManId;
  final String vehicleId;
  final String salePointId;
  final String remarks;
  final String finalAmount;
  final List<OrderItem> orderItems;
  final List<SundryExpense>? sundryExpenses;

  SalesInvoiceRequest({
    required this.unitCode,
    required this.userId,
    required this.orderDate,
    required this.deliveryDate,
    required this.deliveryToId,
    required this.billingToId,
    required this.billingToType,
    required this.salesManId,
    required this.vehicleId,
    required this.salePointId,
    required this.remarks,
    required this.finalAmount,
    required this.orderItems,
    this.sundryExpenses,
  });

  Map<String, dynamic> toJson() => {
    'unitCode': unitCode,
    'userId': userId,
    'orderDate': orderDate,
    'deliveryDate': deliveryDate,
    'deliveryToId': deliveryToId,
    'billingToId': billingToId,
    'billingToType': billingToType,
    'salePointId': salePointId,
    'gatepassId': vehicleId,
    'salesManId': salesManId,
    'remarks': remarks,
    'finalAmount': finalAmount,
    'orderItems': orderItems.map((item) => item.toJson()).toList(),
    'SundryExpenses': sundryExpenses?.map((item) => item.toJson()).toList(),
  };
}

class OrderItem {
  final int itemId;
  final String itemName;
  final String originName;
  final String originId;
  final String count;
  final String uom;
  final String totalQty;
  final String salesPrice;
  final String guidePrice;
  final String? brandName;
  final int? brandId;
  final String? condition;
  final int? conditionId;
  final String? tax;
  final double? discount;

  OrderItem({
    required this.itemId,
    required this.itemName,
    required this.originName,
    required this.originId,
    required this.count,
    required this.uom,
    required this.totalQty,
    required this.salesPrice,
    required this.guidePrice,
    this.brandName,
    this.brandId,
    this.condition,
    this.conditionId,
    this.tax,
    this.discount,
  });

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'itemName': itemName,
    'originName': originName,
    'originId': originId,
    'count': count,
    'uom': uom,
    'totalQty': totalQty,
    'salesPrice': salesPrice,
    'guidePrice': guidePrice,
    'brandName': brandName,
    'brandId': brandId,
    'condition': condition,
    'conditionId': conditionId,
    'tax': tax,
    'discount': discount,
  };
}

class SundryExpense {
  final int costingInvoiceExpensesId;
  final int accountTypeId;
  final String accountType;
  final double amount;
  final String tax;
  final double totalAmount;
  final String sundryType;
  final String sundryRateType;
  final double rate;
  final String calculatedOn;
  final bool ledgerMapping;
  final bool tdsApplicable;
  final int tdsMasterId;
  final double individualPer;
  final String hsnCode;

  SundryExpense({
    required this.costingInvoiceExpensesId,
    required this.accountTypeId,
    required this.accountType,
    required this.amount,
    required this.tax,
    required this.totalAmount,
    required this.sundryType,
    required this.sundryRateType,
    required this.rate,
    required this.calculatedOn,
    required this.ledgerMapping,
    required this.tdsApplicable,
    required this.tdsMasterId,
    required this.individualPer,
    required this.hsnCode,
  });

  Map<String, dynamic> toJson() => {
    'costingInvoiceExpensesId': costingInvoiceExpensesId,
    'accountTypeId': accountTypeId,
    'accountType': accountType,
    'amount': amount,
    'tax': tax,
    'totalAmount': totalAmount,
    'sundryType': sundryType,
    'sundryRateType': sundryRateType,
    'rate': rate,
    'calculatedOn': calculatedOn,
    'ledgerMapping': ledgerMapping,
    'tdsApplicable': tdsApplicable,
    'tdsMasterId': tdsMasterId,
    'individualPer': individualPer,
    'hsnCode': hsnCode,
  };
}
