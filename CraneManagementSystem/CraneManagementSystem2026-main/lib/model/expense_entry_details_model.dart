class ExpenseEntryDetailsResponseModel {
  final int statusCode;
  final String status;
  final String message;
  final List<ExpenseEntryDetails> data;

  ExpenseEntryDetailsResponseModel({
    this.statusCode = 0,
    this.status = '',
    this.message = '',
    this.data = const [],
  });

  factory ExpenseEntryDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseEntryDetailsResponseModel(
      statusCode: json['StatusCode'] ?? 0,
      status: json['Status'] ?? '',
      message: json['Message'] ?? '',
      data: (json['data'] as List<dynamic>?)?.map((item) => ExpenseEntryDetails.fromJson(item)).toList() ?? [],
    );
  }
}

class ExpenseEntryDetails {
  final String expenseEntryDetailsID;
  final String expenseEntryID;
  final String expenseHeadID;
  final String expenseHeadName;
  final String expenseAmount;
  final String igstAmount;
  final String cgstAmount;
  final String sgstAmount;
  final String netAmount;
  final String notes;
  final String userID;
  final String gstNo;
  final String invoiceNo;
  final String billOfCopy;
  final String? billOfCopyExt;
  final String vendorID;
  final String vendorName;
  final String vendorCategory;

  ExpenseEntryDetails({
    this.expenseEntryDetailsID = '',
    this.expenseEntryID = '',
    this.expenseHeadID = '',
    this.expenseHeadName = '',
    this.expenseAmount = '',
    this.igstAmount = '',
    this.cgstAmount = '',
    this.sgstAmount = '',
    this.netAmount = '',
    this.notes = '',
    this.userID = '',
    this.gstNo = '',
    this.invoiceNo = '',
    this.billOfCopy = '',
    this.billOfCopyExt,
    this.vendorID = '',
    this.vendorName = '',
    this.vendorCategory = '',
  });

  factory ExpenseEntryDetails.fromJson(Map<String, dynamic> json) {
    return ExpenseEntryDetails(
      expenseEntryDetailsID: json['ExpenseEntryDetailsID'] ?? '',
      expenseEntryID: json['ExpenseEntryID'] ?? '',
      expenseHeadID: json['ExpenseHeadID'] ?? '',
      expenseHeadName: json['ExpenseHeadName'] ?? '',
      expenseAmount: json['ExpenseAmount'] ?? '',
      igstAmount: json['IGSTAmount'] ?? '',
      cgstAmount: json['CGSTAmount'] ?? '',
      sgstAmount: json['SGSTAmount'] ?? '',
      netAmount: json['NetAmount'] ?? '',
      notes: json['Notes'] ?? '',
      userID: json['UserID'] ?? '',
      gstNo: json['GSTNO'] ?? '',
      invoiceNo: json['InvoiceNo'] ?? '',
      billOfCopy: json['BillOfCopy'] ?? '',
      billOfCopyExt: json['BillOfCopyExt'],
      vendorID: json['VendorID'] ?? '',
      vendorName: json['VendorName'] ?? '',
      vendorCategory: json['VendorCategory'] ?? '',
    );
  }
}
