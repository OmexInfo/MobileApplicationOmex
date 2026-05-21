int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

dynamic _pick(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    if (json.containsKey(key)) return json[key];
  }
  return null;
}

String _normalizeKey(String key) =>
    key.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

class WorkSheetDetailsResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final WorkSheetDetailsData? data;

  WorkSheetDetailsResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory WorkSheetDetailsResponse.fromJson(Map<String, dynamic> json) {
    return WorkSheetDetailsResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      errorCode: json['errorCode'],
      data: json['data'] is Map<String, dynamic>
          ? WorkSheetDetailsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class WorkSheetDetailsData {
  final String? worksheetType;
  final int? worksheetId;
  final List<WorkSheetDetailsItem>? items;

  WorkSheetDetailsData({this.worksheetType, this.worksheetId, this.items});

  factory WorkSheetDetailsData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return WorkSheetDetailsData(
      worksheetType: json['worksheetType'] as String?,
      worksheetId: _parseInt(json['worksheetId']),
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => WorkSheetDetailsItem.fromJson(
                    item.map((k, v) => MapEntry(k.toString(), v)),
                  ),
                )
                .toList()
          : null,
    );
  }
}

class WorkSheetDetailsItem {
  final Map<String, dynamic> raw;
  final int? deckHeightId;
  final String? soldTo;
  final String? email;
  final String? wsDeckDate;
  final String? wo;
  final String? make;
  final String? model;
  final String? vin;
  final String? unit;
  final String? tech;
  final String? techName;
  final String? mfgDeckHeight;
  final String? blockCasting;
  final String? mainBearingHousingBore1;
  final String? mainBearingHousingBore2;
  final String? buildDate;
  final int? dsfOuterHousingToDeckB;
  final int? dsfOuterHousingToDeckA;
  final int? psfOuterHousingToDeckB;
  final int? psfOuterHousingToDeckA;
  final int? dsfHalfOfHousingBoreB;
  final int? dsfHalfOfHousingBoreA;
  final int? psfHalfOfHousingBoreB;
  final int? psfHalfOfHousingBoreA;
  final int? dsfOuterHousingToDeckTotalB;
  final int? dsfOuterHousingToDeckTotalA;
  final int? psfOuterHousingToDeckTotalB;
  final int? psfOuterHousingToDeckTotalA;
  final int? dsrOuterHousingToDeckB;
  final int? dsrOuterHousingToDeckA;
  final int? psrOuterHousingToDeckB;
  final int? psrOuterHousingToDeckA;
  final int? dsrHalfOfHousingBoreB;
  final int? dsrHalfOfHousingBoreA;
  final int? psrHalfOfHousingBoreB;
  final int? psrHalfOfHousingBoreA;
  final int? dsrOuterHousingToDeckTotalB;
  final int? dsrOuterHousingToDeckTotalA;
  final int? psrOuterHousingToDeckTotalB;
  final int? psrOuterHousingToDeckTotalA;
  final int? deckHeight;
  final int? stroke;
  final int? rodLength;
  final int? compressionLength;
  final String? note;
  final String? worksheetClass;
  final String? raceTrack;

  const WorkSheetDetailsItem({
    required this.raw,
    this.deckHeightId,
    this.soldTo,
    this.email,
    this.wsDeckDate,
    this.wo,
    this.make,
    this.model,
    this.vin,
    this.unit,
    this.tech,
    this.techName,
    this.mfgDeckHeight,
    this.blockCasting,
    this.mainBearingHousingBore1,
    this.mainBearingHousingBore2,
    this.buildDate,
    this.dsfOuterHousingToDeckB,
    this.dsfOuterHousingToDeckA,
    this.psfOuterHousingToDeckB,
    this.psfOuterHousingToDeckA,
    this.dsfHalfOfHousingBoreB,
    this.dsfHalfOfHousingBoreA,
    this.psfHalfOfHousingBoreB,
    this.psfHalfOfHousingBoreA,
    this.dsfOuterHousingToDeckTotalB,
    this.dsfOuterHousingToDeckTotalA,
    this.psfOuterHousingToDeckTotalB,
    this.psfOuterHousingToDeckTotalA,
    this.dsrOuterHousingToDeckB,
    this.dsrOuterHousingToDeckA,
    this.psrOuterHousingToDeckB,
    this.psrOuterHousingToDeckA,
    this.dsrHalfOfHousingBoreB,
    this.dsrHalfOfHousingBoreA,
    this.psrHalfOfHousingBoreB,
    this.psrHalfOfHousingBoreA,
    this.dsrOuterHousingToDeckTotalB,
    this.dsrOuterHousingToDeckTotalA,
    this.psrOuterHousingToDeckTotalB,
    this.psrOuterHousingToDeckTotalA,
    this.deckHeight,
    this.stroke,
    this.rodLength,
    this.compressionLength,
    this.note,
    this.worksheetClass,
    this.raceTrack,
  });

  factory WorkSheetDetailsItem.fromJson(Map<String, dynamic> json) {
    return WorkSheetDetailsItem(
      raw: Map<String, dynamic>.from(json),
      deckHeightId: _parseInt(_pick(json, ['deckheightid', 'deckHeightId'])),
      soldTo: _pick(json, ['sold_to', 'Sold_to']) as String?,
      email: _pick(json, ['email', 'Email']) as String?,
      wsDeckDate: _pick(json, ['wsdeck_date', 'wsengbuild_date']) as String?,
      wo: _pick(json, ['wo', 'Wo']) as String?,
      make: _pick(json, ['make', 'Make']) as String?,
      model: _pick(json, ['model', 'Model']) as String?,
      vin: _pick(json, ['vin', 'Vin']) as String?,
      unit: _pick(json, ['unit', 'Unit']) as String?,
      tech: _pick(json, ['tech', 'Tech']) as String?,
      techName: _pick(json, ['tech_name', 'techname', 'TechName']) as String?,
      mfgDeckHeight: json['mfg_deckheight'] as String?,
      blockCasting: json['block_casting'] as String?,
      mainBearingHousingBore1: json['mainbearing_housingbore1'] as String?,
      mainBearingHousingBore2: json['mainbearing_housingbore2'] as String?,
      buildDate: _pick(json, ['build_date', 'createddate']) as String?,
      dsfOuterHousingToDeckB: _parseInt(json['dsf_outerhousingtodeck_b']),
      dsfOuterHousingToDeckA: _parseInt(json['dsf_outerhousingtodeck_a']),
      psfOuterHousingToDeckB: _parseInt(json['psf_outerhousingtodeck_b']),
      psfOuterHousingToDeckA: _parseInt(json['psf_outerhousingtodeck_a']),
      dsfHalfOfHousingBoreB: _parseInt(json['dsf_halfofhousingbore_b']),
      dsfHalfOfHousingBoreA: _parseInt(json['dsf_halfofhousingbore_a']),
      psfHalfOfHousingBoreB: _parseInt(json['psf_halfofhousingbore_b']),
      psfHalfOfHousingBoreA: _parseInt(json['psf_halfofhousingbore_a']),
      dsfOuterHousingToDeckTotalB: _parseInt(
        json['dsf_outerhousingtodecktotal_b'],
      ),
      dsfOuterHousingToDeckTotalA: _parseInt(
        json['dsf_outerhousingtodecktotal_a'],
      ),
      psfOuterHousingToDeckTotalB: _parseInt(
        json['psf_outerhousingtodecktotal_b'],
      ),
      psfOuterHousingToDeckTotalA: _parseInt(
        json['psf_outerhousingtodecktotal_a'],
      ),
      dsrOuterHousingToDeckB: _parseInt(json['dsr_outerhousingtodeck_b']),
      dsrOuterHousingToDeckA: _parseInt(json['dsr_outerhousingtodeck_a']),
      psrOuterHousingToDeckB: _parseInt(json['psr_outerhousingtodeck_b']),
      psrOuterHousingToDeckA: _parseInt(json['psr_outerhousingtodeck_a']),
      dsrHalfOfHousingBoreB: _parseInt(json['dsr_halfofhousingbore_b']),
      dsrHalfOfHousingBoreA: _parseInt(json['dsr_halfofhousingbore_a']),
      psrHalfOfHousingBoreB: _parseInt(json['psr_halfofhousingbore_b']),
      psrHalfOfHousingBoreA: _parseInt(json['psr_halfofhousingbore_a']),
      dsrOuterHousingToDeckTotalB: _parseInt(
        json['dsr_outerhousingtodecktotal_b'],
      ),
      dsrOuterHousingToDeckTotalA: _parseInt(
        json['dsr_outerhousingtodecktotal_a'],
      ),
      psrOuterHousingToDeckTotalB: _parseInt(
        json['psr_outerhousingtodecktotal_b'],
      ),
      psrOuterHousingToDeckTotalA: _parseInt(
        json['psr_outerhousingtodecktotal_a'],
      ),
      deckHeight: _parseInt(_pick(json, ['deckheight', 'deck'])),
      stroke: _parseInt(_pick(json, ['stroke', 'cr_stroke'])),
      rodLength: _parseInt(_pick(json, ['rodlength', 'rd_ctoc'])),
      compressionLength: _parseInt(json['compressionlength']),
      note: _pick(json, ['note', 'ringnotes']) as String?,
      worksheetClass: json['class'] as String?,
      raceTrack: json['racetrack'] as String?,
    );
  }

  dynamic readRaw(String key) {
    if (raw.containsKey(key)) return raw[key];
    final normalized = _normalizeKey(key);
    for (final entry in raw.entries) {
      if (_normalizeKey(entry.key) == normalized) return entry.value;
    }
    return null;
  }

  String? textFrom(List<String> keys) {
    for (final key in keys) {
      final value = readRaw(key);
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}
