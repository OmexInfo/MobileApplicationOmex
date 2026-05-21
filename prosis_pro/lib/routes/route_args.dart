/// Typed route arguments for [AppRoutes.generateRoute].
class EngineSpecDetailsArgs {
  final int engineId;
  final String? engineCode;
  final String? title;

  const EngineSpecDetailsArgs({
    required this.engineId,
    this.engineCode,
    this.title,
  });

  static EngineSpecDetailsArgs fromSettings(Object? arguments) {
    if (arguments is EngineSpecDetailsArgs) return arguments;
    return const EngineSpecDetailsArgs(engineId: 0);
  }
}

class EngineSpecSearchArgs {
  final Map<String, dynamic> basicSearch;
  final List<Map<String, dynamic>>? criteria;
  final String? mode;
  final String? castingNumber;
  final String? castingType;
  final String? castingCriteria;

  const EngineSpecSearchArgs({
    required this.basicSearch,
    this.criteria,
    this.mode,
    this.castingNumber,
    this.castingType,
    this.castingCriteria,
  });

  static EngineSpecSearchArgs? fromSettings(Object? arguments) {
    if (arguments is EngineSpecSearchArgs) return arguments;
    return null;
  }
}

class JobDetailArgs {
  final String workOrderId;

  const JobDetailArgs({required this.workOrderId});

  static JobDetailArgs fromSettings(Object? arguments) {
    if (arguments is JobDetailArgs) return arguments;
    return const JobDetailArgs(workOrderId: '11815');
  }
}

class CustomersDetailsArgs {
  final String customerId;

  const CustomersDetailsArgs({required this.customerId});

  static CustomersDetailsArgs fromSettings(Object? arguments) {
    if (arguments is CustomersDetailsArgs) return arguments;
    return const CustomersDetailsArgs(customerId: 'unknown');
  }
}

class WorkSheetsDetailsArgs {
  final int worksheetId;
  final String worksheetType;

  const WorkSheetsDetailsArgs({
    required this.worksheetId,
    required this.worksheetType,
  });

  static WorkSheetsDetailsArgs fromSettings(Object? arguments) {
    if (arguments is WorkSheetsDetailsArgs) return arguments;
    return const WorkSheetsDetailsArgs(worksheetId: 0, worksheetType: '');
  }
}
