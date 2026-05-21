import 'package:flutter/cupertino.dart';
import 'package:suri_agro_fresh/model/party_response_model.dart';

import 'invoice_response.dart';

class CartItem {
  final int? id;
  final String itemId;
  final String? billToID;
  final String? billToName;
  final String? cartEntryId;
  final String name;
  final String description;
  final String originName;
  final String originId;
  final int totalQty;
  final double salesPrice;
  final String guidePrice;
  final String stockType;
  final String count;
  final String uom;
  final String brandName;
  final int brandId;
  final String condition;
  final int conditionId;
  final String image;
  final String tax;
  double discount;
  bool isDelete;

  CartItem({
    this.id,
    required this.itemId,
    this.billToID,
    this.billToName,
    this.cartEntryId,
    required this.name,
    required this.description,
    required this.originName,
    required this.originId,
    required this.totalQty,
    required this.salesPrice,
    required this.guidePrice,
    required this.stockType,
    required this.count,
    required this.uom,
    required this.brandName,
    required this.brandId,
    required this.condition,
    required this.conditionId,
    required this.image,
    required this.tax,
    this.discount = 0.0,
    this.isDelete = false,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'itemId': itemId,
      'name': name,
      'billToID': billToID,
      'billToName': billToName,
      'cartEntryId': cartEntryId,
      'description': description,
      'originName': originName,
      'originId': originId,
      'totalQty': totalQty,
      'salesPrice': salesPrice,
      'guidePrice': guidePrice,
      'stockType': stockType,
      'count': count,
      'uom': uom,
      'brandName': brandName,
      'brandId': brandId,
      'condition': condition,
      'conditionId': conditionId,
      'image': image,
      'tax': tax,
    };
    if (id != null) {
      map['id'] = id!;
    }
    return map;
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] != null ? map['id'] as int : null,
      itemId: map['itemId']?.toString() ?? '',
      billToID: map['billToID']?.toString() ?? '',
      billToName: map['billToName']?.toString() ?? '',
      cartEntryId: UniqueKey().toString(),
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      originName: map['originName']?.toString() ?? '',
      originId: map['originId']?.toString() ?? '',
      totalQty: (map['totalQty'] is int)
          ? map['totalQty'] as int
          : (map['totalQty'] is double)
          ? (map['totalQty'] as double).toInt()
          : int.tryParse(map['totalQty']?.toString() ?? '0') ?? 0,
      salesPrice: (map['salesPrice'] is double)
          ? map['salesPrice'] as double
          : (map['salesPrice'] is int)
          ? (map['salesPrice'] as int).toDouble()
          : double.tryParse(map['salesPrice']?.toString() ?? '0') ?? 0.0,
      guidePrice: map['guidePrice']?.toString() ?? '',
      stockType: map['stockType']?.toString() ?? '',
      count: map['count']?.toString() ?? '',
      uom: map['uom']?.toString() ?? '',
      brandName: map['brandName']?.toString() ?? '',
      brandId: (map['brandId'] is int)
          ? map['brandId'] as int
          : (map['brandId'] is double)
          ? (map['brandId'] as double).toInt()
          : int.tryParse(map['brandId']?.toString() ?? '0') ?? 0,
      condition: map['condition']?.toString() ?? '',
      conditionId: (map['conditionId'] is int)
          ? map['conditionId'] as int
          : (map['conditionId'] is double)
          ? (map['conditionId'] as double).toInt()
          : int.tryParse(map['conditionId']?.toString() ?? '0') ?? 0,

      tax: map['tax']?.toString() ?? '0',
      image: map['image']?.toString() ?? '',
    );
  }

  CartItem copyWith({int? totalQty, double? salesPrice}) {
    return CartItem(
      id: id ?? id,
      itemId: itemId,
      billToID: billToID,
      billToName: billToName,
      cartEntryId: UniqueKey().toString(),
      name: name,
      description: description,
      originName: originName,
      originId: originId,
      totalQty: totalQty ?? this.totalQty,
      salesPrice: salesPrice ?? this.salesPrice,
      guidePrice: guidePrice,
      stockType: stockType,
      count: count,
      uom: uom,
      brandName: brandName,
      brandId: brandId,
      condition: condition,
      conditionId: conditionId,
      tax: tax,
      image: image,
    );
  }

  factory CartItem.fromInvoiceItem(InvoiceItem item) {
    return CartItem(
      name: item.itemName,
      billToID: "",
      billToName: "",
      cartEntryId: UniqueKey().toString(),
      count: item.count,
      totalQty: item.qty,
      salesPrice: double.parse(item.price.toString()),
      uom: item.uom,
      originName: item.originName,
      image: item.image,
      itemId: item.itemId.toString(),
      description: '',
      originId: item.originId.toString(),
      guidePrice: item.guidePrice.toString(),
      brandName: item.brandName,
      brandId: item.brandId,
      condition: item.condition,
      conditionId: item.conditionId,
      tax: item.tax.toString(),
      stockType: item.stockType,
    );
  }
}
