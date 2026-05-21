double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) {
    final normalized = value.trim().replaceAll(',', '');
    return double.tryParse(normalized);
  }
  return null;
}

class EngineCalculatorResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EngineCalculatorData? data;

  EngineCalculatorResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory EngineCalculatorResponse.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? EngineCalculatorData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class EngineCalculatorData {
  final EngineCalculatorInput? input;
  final EngineCalculatorValues? values;

  EngineCalculatorData({this.input, this.values});

  factory EngineCalculatorData.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorData(
      input: json['input'] is Map<String, dynamic>
          ? EngineCalculatorInput.fromJson(
              json['input'] as Map<String, dynamic>,
            )
          : null,
      values: json['values'] is Map<String, dynamic>
          ? EngineCalculatorValues.fromJson(
              json['values'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class EngineCalculatorInput {
  final double? bore;
  final double? stroke;
  final double? cylinders;
  final double? chamberCc;
  final double? pistonDomeCc;
  final double? gasketBore;
  final double? gasketThickness;
  final double? pistonTop;
  final double? ringDepth;
  final double? deckHeight;
  final double? mill;
  final double? rpm;

  EngineCalculatorInput({
    this.bore,
    this.stroke,
    this.cylinders,
    this.chamberCc,
    this.pistonDomeCc,
    this.gasketBore,
    this.gasketThickness,
    this.pistonTop,
    this.ringDepth,
    this.deckHeight,
    this.mill,
    this.rpm,
  });

  factory EngineCalculatorInput.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorInput(
      bore: _parseDouble(json['bore']),
      stroke: _parseDouble(json['stroke']),
      cylinders: _parseDouble(json['cylinders']),
      chamberCc: _parseDouble(json['chamberCc']),
      pistonDomeCc: _parseDouble(json['pistonDomeCc']),
      gasketBore: _parseDouble(json['gasketBore']),
      gasketThickness: _parseDouble(json['gasketThickness']),
      pistonTop: _parseDouble(json['pistonTop']),
      ringDepth: _parseDouble(json['ringDepth']),
      deckHeight: _parseDouble(json['deckHeight']),
      mill: _parseDouble(json['mill']),
      rpm: _parseDouble(json['rpm']),
    );
  }
}

class EngineCalculatorValues {
  final double? cylCi;
  final double? cylCc;
  final double? cylLtr;
  final double? disCi;
  final double? disCc;
  final double? disLtr;
  final double? chCi;
  final double? chCc;
  final double? chLtr;
  final double? compRatio;
  final double? bsRatio;
  final double? dispRatio;
  final double? pistonSpeed;
  final double? rpm;

  EngineCalculatorValues({
    this.cylCi,
    this.cylCc,
    this.cylLtr,
    this.disCi,
    this.disCc,
    this.disLtr,
    this.chCi,
    this.chCc,
    this.chLtr,
    this.compRatio,
    this.bsRatio,
    this.dispRatio,
    this.pistonSpeed,
    this.rpm,
  });

  factory EngineCalculatorValues.fromJson(Map<String, dynamic> json) {
    return EngineCalculatorValues(
      cylCi: _parseDouble(json['cylCi']),
      cylCc: _parseDouble(json['cylCc']),
      cylLtr: _parseDouble(json['cylLtr']),
      disCi: _parseDouble(json['disCi'] ?? json['dispCi']),
      disCc: _parseDouble(json['disCc'] ?? json['dispCc']),
      disLtr: _parseDouble(json['disLtr'] ?? json['dispLtr']),
      chCi: _parseDouble(json['chCi']),
      chCc: _parseDouble(json['chCc']),
      chLtr: _parseDouble(json['chLtr']),
      compRatio: _parseDouble(json['compRatio']),
      bsRatio: _parseDouble(json['bsRatio']),
      dispRatio: _parseDouble(json['dispRatio']),
      pistonSpeed: _parseDouble(json['pistonSpeed']),
      rpm: _parseDouble(json['rpm']),
    );
  }
}
