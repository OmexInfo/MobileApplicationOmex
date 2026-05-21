class Party {
  final String partyId;
  final String partyName;
  final String partyType;
  final String businessType;
  final String state;
  final String gstNo;
  final String panNo;
  final String isTaxEditable;
  final String addressesId;
  final bool isPartySuspended;
  final bool isPartyInActive;

  Party({
    required this.partyId,
    required this.partyName,
    required this.partyType,
    required this.businessType,
    required this.state,
    required this.gstNo,
    required this.panNo,
    required this.isTaxEditable,
    required this.addressesId,
    required this.isPartySuspended,
    required this.isPartyInActive,
  });

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      partyId: json['partyId']?.toString() ?? '',
      partyName: json['partyName']?.toString() ?? '',
      partyType: json['partyType'] ?? '',
      businessType: json['businessType']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      gstNo: json['gstNo']?.toString() ?? '',
      panNo: json['panNo']?.toString() ?? '',
      isTaxEditable: json['isTaxEditable']?.toString() ?? '0',
      addressesId: json['addressesId']?.toString() ?? '0',
      isPartySuspended: json['isPartySuspended'] ?? false,
      isPartyInActive: json['isPartyInActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partyId': partyId,
      'partyName': partyName,
      'partyType': partyType,
      'businessType': businessType,
      'state': state,
      'gstNo': gstNo,
      'panNo': panNo,
      'isTaxEditable': isTaxEditable,
      'addressesId': addressesId,
      'isPartySuspended': isPartySuspended,
      'isPartyInActive': isPartyInActive,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    return other is Party && partyId == other.partyId && addressesId == other.addressesId && partyName == other.partyName && partyType == other.partyType;
  }

  @override
  int get hashCode => partyId.hashCode;
}
