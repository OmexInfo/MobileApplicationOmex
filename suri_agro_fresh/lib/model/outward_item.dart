class OutwardItem {
  final String lotNo;
  final String item;
  final String brand;
  final String origin;
  final String marks;
  final int countBatchNo;
  final String uom;
  final double guidePrice;
  final int qty;
  final double price;
  final String hsnCode;
  final double amount;
  final String remarks;

  OutwardItem({
    required this.lotNo,
    required this.item,
    required this.brand,
    required this.origin,
    required this.marks,
    required this.countBatchNo,
    required this.uom,
    required this.guidePrice,
    required this.qty,
    required this.price,
    required this.hsnCode,
    required this.amount,
    this.remarks = '',
  });

  factory OutwardItem.fromJson(Map<String, dynamic> json) {
    return OutwardItem(
      lotNo: json['lotNo'] ?? '',
      item: json['item'] ?? '',
      brand: json['brand'] ?? '',
      origin: json['origin'] ?? '',
      marks: json['marks'] ?? '',
      countBatchNo: json['countBatchNo'] ?? 0,
      uom: json['uom'] ?? '',
      guidePrice: (json['guidePrice'] ?? 0).toDouble(),
      qty: json['qty'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      hsnCode: json['hsnCode'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      remarks: json['remarks'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lotNo': lotNo,
      'item': item,
      'brand': brand,
      'origin': origin,
      'marks': marks,
      'countBatchNo': countBatchNo,
      'uom': uom,
      'guidePrice': guidePrice,
      'qty': qty,
      'price': price,
      'hsnCode': hsnCode,
      'amount': amount,
      'remarks': remarks,
    };
  }

  OutwardItem copyWith({
    String? lotNo,
    String? item,
    String? brand,
    String? origin,
    String? marks,
    int? countBatchNo,
    String? uom,
    double? guidePrice,
    int? qty,
    double? price,
    String? hsnCode,
    double? amount,
    String? remarks,
  }) {
    return OutwardItem(
      lotNo: lotNo ?? this.lotNo,
      item: item ?? this.item,
      brand: brand ?? this.brand,
      origin: origin ?? this.origin,
      marks: marks ?? this.marks,
      countBatchNo: countBatchNo ?? this.countBatchNo,
      uom: uom ?? this.uom,
      guidePrice: guidePrice ?? this.guidePrice,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      hsnCode: hsnCode ?? this.hsnCode,
      amount: amount ?? this.amount,
      remarks: remarks ?? this.remarks,
    );
  }
}
