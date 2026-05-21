class CustomersResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CustomersData? data;

  CustomersResponse({this.success, this.message, this.errorCode, this.data});

  factory CustomersResponse.fromJson(Map<String, dynamic> json) {
    return CustomersResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CustomersData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CustomersData {
  final int? page;
  final int? pageSize;
  final int? count;
  final int? total;
  final List<CustomerItem>? items;

  CustomersData({
    this.page,
    this.pageSize,
    this.count,
    this.total,
    this.items,
  });

  factory CustomersData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CustomersData(
      page: json['page'] as int?,
      pageSize: json['pageSize'] as int?,
      count: json['count'] as int?,
      total: json['total'] as int?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CustomerItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class CustomerItem {
  final int? id;
  final String? acct;
  final String? company;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? cell;
  final String? email;
  /// Display name/email of the user who created the customer (API: CreatorName, etc.).
  final String? creatorName;
  final int? createdBy;

  CustomerItem({
    this.id,
    this.acct,
    this.company,
    this.firstName,
    this.lastName,
    this.phone,
    this.cell,
    this.email,
    this.creatorName,
    this.createdBy,
  });

  static String? _trimmedString(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  factory CustomerItem.fromJson(Map<String, dynamic> json) {
    return CustomerItem(
      id: _toInt(json['id']),
      acct: json['acct'] as String?,
      company: json['company'] as String?,
      firstName: json['fname'] as String?,
      lastName: json['lname'] as String?,
      phone: json['phone'] as String?,
      cell: json['cell'] as String?,
      email: json['email'] as String?,
      creatorName:
          _trimmedString(json['CreatorName']) ??
          _trimmedString(json['creatorName']) ??
          _trimmedString(json['CreatedByName']) ??
          _trimmedString(json['CreatorEmail']) ??
          _trimmedString(json['creatorEmail']),
      createdBy:
          _toInt(json['CBy']) ??
          _toInt(json['cby']) ??
          _toInt(json['createdBy']),
    );
  }
}
