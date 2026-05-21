class ExistingInvoice {
  final int costingInvoiceId;
  final String costingInvoiceNo;

  ExistingInvoice({
    required this.costingInvoiceId,
    required this.costingInvoiceNo,
  });

  factory ExistingInvoice.fromJson(Map<String, dynamic> json) {
    return ExistingInvoice(
      costingInvoiceId: json['costingInvoiceId'],
      costingInvoiceNo: json['costingInvoiceNo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'costingInvoiceId': costingInvoiceId,
      'costingInvoiceNo': costingInvoiceNo,
    };
  }
}
