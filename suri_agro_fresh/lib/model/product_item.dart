class ProductItem {
  final int itemId;
  final String itemName;
  final String image;
  //
  final String originName;
  final String originId;
  final String uom;
  final String description;
  final String guidePrice;
  final String stockType;
  //
  final String brandName;
  final int brandId;
  final String condition;
  final int conditionId;
  //
  final String count;
  final String totalQty;
  final String countQtyPairs;
  final String tax;
  final List<CountWiseQty> countWiseQty;

  ProductItem({
    required this.itemId,
    required this.itemName,
    required this.image,
    required this.originName,
    required this.originId,
    required this.uom,
    required this.description,
    required this.guidePrice,
    required this.stockType,
    required this.count,
    required this.totalQty,
    required this.countQtyPairs,
    required this.tax,
    required this.countWiseQty,
    required this.brandName,
    required this.brandId,
    required this.condition,
    required this.conditionId,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      itemId: json['itemId'] ?? 0,
      itemName: json['itemName'] ?? '',
      image: json['image'] ?? '',
      originName: json['originName'] ?? '',
      originId: json['originId'] ?? '',
      uom: json['uom'] ?? '',
      description: json['description'] ?? '',
      guidePrice: json['guidePrice'] ?? '',
      stockType: json['stockType'] ?? '',
      count: json['count'] ?? '',
      totalQty: json['totalQty'] ?? '0',
      countQtyPairs: json['countQtyPairs'] ?? '',
      tax: json['tax'] ?? '',
      brandName: json['brandName'] ?? '',
      brandId: json['brandId'] ?? 0,
      condition: json['condition'] ?? '',
      conditionId: json['conditionId'] ?? 0,
      countWiseQty: (json['countWiseQty'] as List<dynamic>? ?? [])
          .map((e) => CountWiseQty.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'image': image,
      'originName': originName,
      'originId': originId,
      'uom': uom,
      'description': description,
      'guidePrice': guidePrice,
      'stockType': stockType,
      'count': count,
      'totalQty': totalQty,
      'countQtyPairs': countQtyPairs,
      'tax': tax,
      'brandName': brandName,
      'brandId': brandId,
      'condition': condition,
      'conditionId': conditionId,
      'countWiseQty': countWiseQty.map((e) => e.toJson()).toList(),
    };
  }
}

class CountWiseQty {
  final String count;
  final int countQty;

  CountWiseQty({required this.count, required this.countQty});

  factory CountWiseQty.fromJson(Map<String, dynamic> json) {
    return CountWiseQty(count: json['count'] ?? '', countQty: json['countQty'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'count': count, 'countQty': countQty};
  }
}
