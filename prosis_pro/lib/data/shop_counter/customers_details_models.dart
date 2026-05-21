class CustomersDetailsResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final CustomersDetailsData? data;

  CustomersDetailsResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory CustomersDetailsResponse.fromJson(Map<String, dynamic> json) {
    return CustomersDetailsResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? CustomersDetailsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class CustomersDetailsData {
  final int? customerId;
  final List<CustomerDetailsItem>? items;

  CustomersDetailsData({this.customerId, this.items});

  factory CustomersDetailsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CustomersDetailsData(
      customerId: json['customerId'] as int?,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => CustomerDetailsItem.fromJson(
                  item.map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList()
          : null,
    );
  }
}

class CustomerDetailsItem {
  final int? id;
  final String? acct;
  final String? company;
  final String? firstName;
  final String? lastName;
  final String? address1;
  final String? city;
  final String? state;
  final String? zip;
  final String? phone;
  final String? fax;
  final String? cell;
  final String? email;
  final String? note;
  final int? createdBy;
  /// Creator display string when API sends a name/email (e.g. CreatorName).
  final String? creatorName;
  final String? createdDate;
  final int? updatedBy;
  final String? updatedDate;
  final bool? isActive;
  final int? companyId;

  CustomerDetailsItem({
    this.id,
    this.acct,
    this.company,
    this.firstName,
    this.lastName,
    this.address1,
    this.city,
    this.state,
    this.zip,
    this.phone,
    this.fax,
    this.cell,
    this.email,
    this.note,
    this.createdBy,
    this.creatorName,
    this.createdDate,
    this.updatedBy,
    this.updatedDate,
    this.isActive,
    this.companyId,
  });

  static String? _trimmedString(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  factory CustomerDetailsItem.fromJson(Map<String, dynamic> json) {
    return CustomerDetailsItem(
      id: json['id'] as int?,
      acct: json['acct'] as String?,
      company: json['company'] as String?,
      firstName: json['fname'] as String?,
      lastName: json['lname'] as String?,
      address1: json['address1'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      zip: json['zip'] as String?,
      phone: json['phone'] as String?,
      fax: json['fax'] as String?,
      cell: json['cell'] as String?,
      email: json['email'] as String?,
      note: json['note'] as String?,
      createdBy: (json['CBy'] as num?)?.toInt() ??
          (json['cby'] as num?)?.toInt() ??
          (json['createdBy'] as num?)?.toInt(),
      creatorName: CustomerDetailsItem._trimmedString(json['CreatorName']) ??
          CustomerDetailsItem._trimmedString(json['creatorName']) ??
          CustomerDetailsItem._trimmedString(json['CreatedByName']) ??
          CustomerDetailsItem._trimmedString(json['CreatorEmail']) ??
          CustomerDetailsItem._trimmedString(json['creatorEmail']),
      createdDate: json['CD'] as String?,
      updatedBy: json['UBy'] as int?,
      updatedDate: json['UD'] as String?,
      isActive: json['IsActive'] as bool?,
      companyId: json['intCompanyID'] as int?,
    );
  }
}
