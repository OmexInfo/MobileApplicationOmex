class ExpenseEntryRemainBalanceModel {
  final int statusCode;
  final String status;
  final String message;
  final double totalAdvanceBalance;
  final double remainingAdvanceBalance;

  ExpenseEntryRemainBalanceModel({
    required this.statusCode,
    required this.status,
    required this.message,
    required this.totalAdvanceBalance,
    required this.remainingAdvanceBalance,
  });

  factory ExpenseEntryRemainBalanceModel.fromJson(Map<String, dynamic> json) {
    return ExpenseEntryRemainBalanceModel(
      statusCode: json['StatusCode'] as int,
      status: json['Status'] as String,
      message: json['Message'] as String,
      totalAdvanceBalance: double.parse(json['TotalAdvanceBalance']),
      remainingAdvanceBalance: double.parse(json['RemainingAdvanceBalance']),
    );
  }
}
