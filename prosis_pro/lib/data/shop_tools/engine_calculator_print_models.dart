class EngineCalculatorPrintResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EngineCalculatorPrintData? data;

  EngineCalculatorPrintResponse({this.success, this.message, this.errorCode, this.data});

  factory EngineCalculatorPrintResponse.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorPrintResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? EngineCalculatorPrintData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EngineCalculatorPrintData {
  final String? title;
  final String? printHtml;
  final String? printUrl;

  EngineCalculatorPrintData({this.title, this.printHtml, this.printUrl});

  factory EngineCalculatorPrintData.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorPrintData(
      title: json['title'] as String?,
      printHtml: json['printHtml'] as String?,
      printUrl: json['printUrl'] as String?,
    );
  }
}
