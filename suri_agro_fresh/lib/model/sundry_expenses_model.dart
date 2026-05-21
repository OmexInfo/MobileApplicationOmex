import 'package:suri_agro_fresh/model/sundry_response.dart';
import 'package:suri_agro_fresh/model/tds_response.dart';

import 'TaxResponse.dart';

class SundryExpensesModel {
  final String? id;
  final int? costingInvoiceExpensesId;
  final String? amount;
  final String? expenseLeger;
  final String? hsn_sac;
  final SundryItem? sundryType;
  final TaxItem? tax;
  final TdsItem? tds;
  final bool? isEdit;
  final bool? isAdd;

  SundryExpensesModel({
    this.id,
    this.costingInvoiceExpensesId,
    this.amount,
    this.expenseLeger,
    this.hsn_sac,
    this.sundryType,
    this.tax,
    this.tds,
    this.isEdit = true,
    this.isAdd = false,
  });

  SundryExpensesModel copyWith({
    String? id,
    int? costingInvoiceExpensesId,
    String? amount,
    String? expenseLeger,
    String? hsn_sac,
    SundryItem? sundryType,
    TaxItem? tax,
    TdsItem? tds,
  }) {
    return SundryExpensesModel(
      id: id ?? this.id,
      costingInvoiceExpensesId: costingInvoiceExpensesId ?? this.costingInvoiceExpensesId,
      expenseLeger: expenseLeger ?? this.expenseLeger,
      hsn_sac: hsn_sac ?? this.hsn_sac,
      sundryType: sundryType ?? this.sundryType,
      tax: tax ?? this.tax,
      tds: tds ?? this.tds,
    );
  }
}
