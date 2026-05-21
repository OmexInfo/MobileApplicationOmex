class OrdersResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final OrdersData? data;

  OrdersResponse({this.success, this.message, this.errorCode, this.data});

  factory OrdersResponse.fromJson(Map<String, dynamic> json) {
    return OrdersResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? OrdersData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class OrdersData {
  final int? page;
  final int? pageSize;
  final int? count;
  final int? total;
  final List<OrderItem>? items;

  OrdersData({this.page, this.pageSize, this.count, this.total, this.items});

  factory OrdersData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return OrdersData(
      page: (json['page'] as num?)?.toInt(),
      pageSize: (json['pageSize'] as num?)?.toInt(),
      count: (json['count'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class OrderItem {
  final int? customerId;
  final String? type;
  final int? id;
  final int? number;
  final String? description;
  final String? status;
  final String? createDate;
  final String? dueDate;
  final String? note;
  final int? tax1;
  final int? tax2;
  final double? other;
  final double? amount;
  final String? customerName;
  final String? company;
  final String? type1;
  final String? phone;
  final String? acct;
  final String? fax;
  final String? cell;
  final String? email;
  final String? creatorName;
  final String? updatorName;

  OrderItem({
    this.customerId,
    this.type,
    this.id,
    this.number,
    this.description,
    this.status,
    this.createDate,
    this.dueDate,
    this.note,
    this.tax1,
    this.tax2,
    this.other,
    this.amount,
    this.customerName,
    this.company,
    this.type1,
    this.phone,
    this.acct,
    this.fax,
    this.cell,
    this.email,
    this.creatorName,
    this.updatorName,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      customerId: (json['custid'] as num?)?.toInt(),
      type: json['Type'] as String?,
      id: (json['id'] as num?)?.toInt(),
      number: (json['number'] as num?)?.toInt(),
      description: json['description'] as String?,
      status: json['status'] as String?,
      createDate: json['createdate'] as String?,
      dueDate: json['duedate'] as String?,
      note: json['note'] as String?,
      tax1: (json['tax1'] as num?)?.toInt(),
      tax2: (json['tax2'] as num?)?.toInt(),
      other: (json['other'] as num?)?.toDouble(),
      amount: (json['amount'] as num?)?.toDouble(),
      customerName: json['CostomerName'] as String?,
      company: json['company'] as String?,
      type1: json['Type1'] as String?,
      phone: json['phone'] as String?,
      acct: json['acct'] as String?,
      fax: json['fax'] as String?,
      cell: json['cell'] as String?,
      email: json['email'] as String?,
      creatorName: json['CreatorName'] as String?,
      updatorName: json['UpdatorName'] as String?,
    );
  }
}
