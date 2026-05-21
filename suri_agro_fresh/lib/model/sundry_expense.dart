class SundryExpense {
  final String sundryType;
  final double amount;
  final String expenseLedger;
  final String hsnSacCode;
  final String id;

  SundryExpense({required this.sundryType, required this.amount, required this.expenseLedger, required this.hsnSacCode, String? id})
    : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  factory SundryExpense.fromJson(Map<String, dynamic> json) {
    return SundryExpense(
      sundryType: json['sundryType'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      expenseLedger: json['expenseLedger'] ?? '',
      hsnSacCode: json['hsnSacCode'] ?? '',
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'sundryType': sundryType, 'amount': amount, 'expenseLedger': expenseLedger, 'hsnSacCode': hsnSacCode};
  }

  SundryExpense copyWith({String? sundryType, double? amount, String? expenseLedger, String? hsnSacCode, String? id}) {
    return SundryExpense(
      sundryType: sundryType ?? this.sundryType,
      amount: amount ?? this.amount,
      expenseLedger: expenseLedger ?? this.expenseLedger,
      hsnSacCode: hsnSacCode ?? this.hsnSacCode,
      id: id ?? this.id,
    );
  }
}
