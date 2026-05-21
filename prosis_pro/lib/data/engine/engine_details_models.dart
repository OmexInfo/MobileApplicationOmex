Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return null;
}

List<Map<String, dynamic>> _asMapList(dynamic value) {
  if (value is! List) return const [];
  return value.map(_asMap).whereType<Map<String, dynamic>>().toList();
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim());
}

bool? _toBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

String? _toStr(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// First non-empty string among explicit [keys], then case-insensitive map match.
String? _firstStr(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final v = _toStr(json[key]);
    if (v != null) return v;
  }
  for (final key in keys) {
    final want = key.toLowerCase();
    for (final e in json.entries) {
      if (e.key.toString().toLowerCase() == want) {
        final v = _toStr(e.value);
        if (v != null) return v;
      }
    }
  }
  return null;
}

class EngineDetailsResponse {
  final bool? success;
  final String? message;
  final Object? errorCode;
  final EngineDetailsData? data;

  EngineDetailsResponse({
    this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory EngineDetailsResponse.fromJson(Map<String, dynamic> json) {
    return EngineDetailsResponse(
      success: _toBool(json['success']),
      message: _toStr(json['message']),
      errorCode: json['errorCode'],
      data: _asMap(json['data']) != null
          ? EngineDetailsData.fromJson(_asMap(json['data'])!)
          : null,
    );
  }
}

class EngineDetailsData {
  final int? engineId;
  final List<EngineDetailsHistory>? history;
  final List<EngineDetailsHead>? head;
  final List<EngineDetailsBlock>? block;
  final List<EngineDetailsCrank>? crank;
  final List<EngineDetailsCRod>? cRod;
  final List<EngineDetailsCam>? cam;
  final List<EngineDetailsTuneUp>? tuneUp;
  final List<EngineDetailsTorque>? torque;
  final List<Map<String, dynamic>>? note;
  final List<EngineDetailsGraphic>? graphics;
  final List<EngineDetailsPart>? parts;
  final List<EngineDetailsCasting>? castings;
  final List<Map<String, dynamic>>? bulletinSummary;
  final List<EngineDetailsArticles>? articles;
  final List<EngineDetailsSponsor>? sponsor;
  final List<EngineDetailsFavorite>? favorite;

  EngineDetailsData({
    this.engineId,
    this.history,
    this.head,
    this.block,
    this.crank,
    this.cRod,
    this.cam,
    this.tuneUp,
    this.torque,
    this.note,
    this.graphics,
    this.parts,
    this.castings,
    this.bulletinSummary,
    this.articles,
    this.sponsor,
    this.favorite,
  });

  factory EngineDetailsData.fromJson(Map<String, dynamic> json) {
    final history = _asMapList(
      json['history'],
    ).map(EngineDetailsHistory.fromJson).toList();
    final head = _asMapList(
      json['head'],
    ).map(EngineDetailsHead.fromJson).toList();
    final block = _asMapList(
      json['block'],
    ).map(EngineDetailsBlock.fromJson).toList();
    final crank = _asMapList(
      json['crank'],
    ).map(EngineDetailsCrank.fromJson).toList();
    final cRod = _asMapList(
      json['cRod'],
    ).map(EngineDetailsCRod.fromJson).toList();
    final cam = _asMapList(json['cam']).map(EngineDetailsCam.fromJson).toList();
    final tuneUp = _asMapList(
      json['tuneUp'],
    ).map(EngineDetailsTuneUp.fromJson).toList();
    final torque = _asMapList(
      json['torque'],
    ).map(EngineDetailsTorque.fromJson).toList();
    final graphics = _asMapList(
      json['graphics'],
    ).map(EngineDetailsGraphic.fromJson).toList();
    final parts = _asMapList(
      json['parts'],
    ).map(EngineDetailsPart.fromJson).toList();
    final castings = _asMapList(
      json['castings'],
    ).map(EngineDetailsCasting.fromJson).toList();
    final bulletinSummary = _asMapList(json['bulletinSummary']);
    final articles = _asMapList(
      json['articles'],
    ).map(EngineDetailsArticles.fromJson).toList();
    final sponsor = _asMapList(
      json['sponsor'],
    ).map(EngineDetailsSponsor.fromJson).toList();
    final favorite = _asMapList(
      json['favorite'],
    ).map(EngineDetailsFavorite.fromJson).toList();
    final noteMaps = _asMapList(json['note'])
        .map(EngineDetailsNote.fromJson)
        .map((n) => n.toMap())
        .toList();
    return EngineDetailsData(
      engineId: _toInt(json['engineId']),
      history: history.isEmpty ? null : history,
      head: head.isEmpty ? null : head,
      block: block.isEmpty ? null : block,
      crank: crank.isEmpty ? null : crank,
      cRod: cRod.isEmpty ? null : cRod,
      cam: cam.isEmpty ? null : cam,
      tuneUp: tuneUp.isEmpty ? null : tuneUp,
      torque: torque.isEmpty ? null : torque,
      note: noteMaps.isEmpty ? null : noteMaps,
      graphics: graphics.isEmpty ? null : graphics,
      parts: parts.isEmpty ? null : parts,
      castings: castings.isEmpty ? null : castings,
      bulletinSummary: bulletinSummary.isEmpty ? null : bulletinSummary,
      articles: articles.isEmpty ? null : articles,
      sponsor: sponsor.isEmpty ? null : sponsor,
      favorite: favorite.isEmpty ? null : favorite,
    );
  }
}

String? _fuelToDisplay(dynamic value) {
  if (value == null) return null;
  if (value is int || value is num) return value.toString();
  return _toStr(value);
}

class EngineDetailsHistory {
  final int? fromYear;
  final int? toYear;
  final double? liter;
  final int? cid;
  final String? vinCode;
  final String? engineModelNumber;
  final String? year;
  final String? cylinder;
  final String? valvesCylinder;
  final String? fireOrd;
  final String? compression;
  final String? stroke;
  final String? cylBore;
  final String? camshaft;
  final String? valvesAdjustment;
  final String? division;
  final String? comment;
  final String? model;
  final String? make;
  final String? interference;
  /// API may send int (e.g. 1/2) or string; stored as display string.
  final String? fuel;
  final String? eDate;
  final String? uDate;
  final int? engineRecordId;
  final int? engArea;
  final String? esNumber;

  EngineDetailsHistory({
    this.fromYear,
    this.toYear,
    this.liter,
    this.cid,
    this.vinCode,
    this.engineModelNumber,
    this.year,
    this.cylinder,
    this.valvesCylinder,
    this.fireOrd,
    this.compression,
    this.stroke,
    this.cylBore,
    this.camshaft,
    this.valvesAdjustment,
    this.division,
    this.comment,
    this.model,
    this.make,
    this.interference,
    this.fuel,
    this.eDate,
    this.uDate,
    this.engineRecordId,
    this.engArea,
    this.esNumber,
  });

  factory EngineDetailsHistory.fromJson(Map<String, dynamic> json) {
    return EngineDetailsHistory(
      fromYear: _toInt(json['FromYear']),
      toYear: _toInt(json['ToYear']),
      liter: _toDouble(json['liter']),
      cid: _toInt(json['cid']),
      vinCode: _toStr(json['vincode']),
      engineModelNumber: _toStr(json['enginemodelnumber']),
      year: _toStr(json['year']),
      cylinder: _toStr(json['cylinder']),
      valvesCylinder: _firstStr(json, ['ValvesCylinder', 'valvesCylinder']),
      fireOrd: _firstStr(json, ['FireOrd', 'fireord', 'FiringOrder']),
      compression: _firstStr(json, ['Compression', 'compression']),
      stroke: _firstStr(json, ['Stroke', 'stroke']),
      cylBore: _firstStr(json, ['CylBore', 'cylbore']),
      camshaft: _firstStr(json, ['camshaft', 'Camshaft']),
      valvesAdjustment: _firstStr(json, [
        'valvesadjustment',
        'ValvesAdjustment',
        'Valvesadjustment',
      ]),
      division: _toStr(json['division']),
      comment: _toStr(json['comment']),
      model: _toStr(json['model']),
      make: _toStr(json['make']),
      interference: _toStr(json['interference']),
      fuel: _fuelToDisplay(json['fuel']),
      eDate: _firstStr(json, ['edate', 'EDate', 'eDate']),
      uDate: _firstStr(json, ['UDate', 'uDate']),
      engineRecordId: _toInt(json['engineid']),
      engArea: _toInt(json['engarea']),
      esNumber: _toStr(json['es_number']),
    );
  }
}

/// Engine notes row (`note` array in engine-details API).
class EngineDetailsNote {
  final int? engineId;
  final int? intUserId;
  final String? crkey;
  final String? note;
  final String? hDate;
  final String? eDate;
  final String? uDate;
  final String? pdf;
  final String? caption;

  EngineDetailsNote({
    this.engineId,
    this.intUserId,
    this.crkey,
    this.note,
    this.hDate,
    this.eDate,
    this.uDate,
    this.pdf,
    this.caption,
  });

  factory EngineDetailsNote.fromJson(Map<String, dynamic> json) {
    return EngineDetailsNote(
      engineId: _toInt(json['EngineID']),
      intUserId: _toInt(json['intUserID']),
      crkey: _toStr(json['Crkey']),
      note: _toStr(json['Note']),
      hDate: _toStr(json['HDate']),
      eDate: _toStr(json['EDate']),
      uDate: _toStr(json['UDate']),
      pdf: _toStr(json['Pdf'] ?? json['pdf']),
      caption: _toStr(json['Caption'] ?? json['caption']),
    );
  }

  /// Map for [NotesContent] and other legacy map-based UI.
  Map<String, dynamic> toMap() => {
        'EngineID': engineId,
        'intUserID': intUserId,
        'Crkey': crkey,
        'Note': note,
        'HDate': hDate,
        'EDate': eDate,
        'UDate': uDate,
        'Pdf': pdf,
        'Caption': caption,
      };
}

class EngineDetailsHead {
  final Map<String, dynamic> raw;
  EngineDetailsHead(this.raw);
  factory EngineDetailsHead.fromJson(Map<String, dynamic> json) =>
      EngineDetailsHead(json);
}

class EngineDetailsBlock {
  final Map<String, dynamic> raw;
  EngineDetailsBlock(this.raw);
  factory EngineDetailsBlock.fromJson(Map<String, dynamic> json) =>
      EngineDetailsBlock(json);
}

class EngineDetailsCrank {
  final Map<String, dynamic> raw;
  EngineDetailsCrank(this.raw);
  factory EngineDetailsCrank.fromJson(Map<String, dynamic> json) =>
      EngineDetailsCrank(json);
}

class EngineDetailsCRod {
  final Map<String, dynamic> raw;
  EngineDetailsCRod(this.raw);
  factory EngineDetailsCRod.fromJson(Map<String, dynamic> json) =>
      EngineDetailsCRod(json);
}

class EngineDetailsCam {
  final Map<String, dynamic> raw;
  EngineDetailsCam(this.raw);
  factory EngineDetailsCam.fromJson(Map<String, dynamic> json) =>
      EngineDetailsCam(json);
}

class EngineDetailsTuneUp {
  final Map<String, dynamic> raw;
  EngineDetailsTuneUp(this.raw);
  factory EngineDetailsTuneUp.fromJson(Map<String, dynamic> json) =>
      EngineDetailsTuneUp(json);
}

class EngineDetailsTorque {
  final Map<String, dynamic> raw;
  EngineDetailsTorque(this.raw);
  factory EngineDetailsTorque.fromJson(Map<String, dynamic> json) =>
      EngineDetailsTorque(json);
}

class EngineDetailsGraphic {
  final String? image;
  final String? title;
  /// Longer text from API when provided (`Description` / `description`).
  final String? description;
  final int? graphicId;
  final int? engineId;
  final String? subject;
  final int? createdBy;
  final int? fileSize;
  final String? category;
  final int? categoryId;
  final int? sort;
  final int? subCategoryId;
  final int? informationId;

  EngineDetailsGraphic({
    this.image,
    this.title,
    this.description,
    this.graphicId,
    this.engineId,
    this.subject,
    this.createdBy,
    this.fileSize,
    this.category,
    this.categoryId,
    this.sort,
    this.subCategoryId,
    this.informationId,
  });

  factory EngineDetailsGraphic.fromJson(Map<String, dynamic> json) {
    return EngineDetailsGraphic(
      image: _toStr(json['image']),
      title: _toStr(json['Title']),
      description: _toStr(json['Description'] ?? json['description']),
      graphicId: _toInt(json['graphicid'] ?? json['graphicId'] ?? json['GraphicID']),
      engineId: _toInt(json['EngineID'] ?? json['engineID']),
      subject: _toStr(json['subject']),
      createdBy: _toInt(json['createdby']),
      fileSize: _toInt(json['FileSize']),
      category: _toStr(json['Category']),
      categoryId: _toInt(json['CategoryID'] ?? json['categoryID']),
      sort: _toInt(json['Sort']),
      subCategoryId: _toInt(json['SubCategoryID']),
      informationId: _toInt(json['InformationID']),
    );
  }
}

class EngineDetailsCasting {
  final String? description;
  final int? engineId;
  final int? counter;
  final String? type;
  final String? number;
  final String? vinCode;
  final String? year;
  final String? comment;
  final String? supplement;
  final String? imagePath;
  final String? imageName;
  final int? counter1;
  final int? createdBy;
  final String? status;

  EngineDetailsCasting({
    this.description,
    this.engineId,
    this.counter,
    this.type,
    this.number,
    this.vinCode,
    this.year,
    this.comment,
    this.supplement,
    this.imagePath,
    this.imageName,
    this.counter1,
    this.createdBy,
    this.status,
  });

  factory EngineDetailsCasting.fromJson(Map<String, dynamic> json) {
    return EngineDetailsCasting(
      description: _toStr(json['Description'] ?? json['description']),
      engineId: _toInt(json['engineid'] ?? json['EngineID']),
      counter: _toInt(json['counter']),
      type: _toStr(json['type'] ?? json['Type']),
      number: _toStr(json['number'] ?? json['Number']),
      vinCode: _toStr(json['vincode'] ?? json['vinCode']),
      year: _toStr(json['year']),
      comment: _toStr(json['comment'] ?? json['Comment']),
      supplement: _toStr(json['supplement']),
      imagePath: _toStr(json['ImagePath'] ?? json['imagePath']),
      imageName: _toStr(json['ImageName'] ?? json['imageName']),
      counter1: _toInt(json['Counter1']),
      createdBy: _toInt(json['CreatedBy']),
      status: _toStr(json['Status']),
    );
  }
}

class EngineDetailsPart {
  final String? partNumber;
  final String? vendor;
  final String? description;
  final String? size;
  final String? quantity;
  final String? notes;

  EngineDetailsPart({
    this.partNumber,
    this.vendor,
    this.description,
    this.size,
    this.quantity,
    this.notes,
  });

  factory EngineDetailsPart.fromJson(Map<String, dynamic> json) {
    return EngineDetailsPart(
      partNumber: _toStr(json['PartNumber'] ?? json['partNumber']),
      vendor: _toStr(json['Vendor'] ?? json['vendor']),
      description: _toStr(json['Description'] ?? json['description']),
      size: _toStr(json['Size'] ?? json['size']),
      quantity: _toStr(json['Quantity'] ?? json['quantity']),
      notes: _toStr(json['Notes'] ?? json['notes']),
    );
  }
}

class EngineDetailsArticles {
  final int? articlesCount;
  EngineDetailsArticles({this.articlesCount});
  factory EngineDetailsArticles.fromJson(Map<String, dynamic> json) =>
      EngineDetailsArticles(articlesCount: _toInt(json['ArticlesCount']));
}

class EngineDetailsSponsor {
  final int? sponsoredId;
  final String? sponsorName;
  final String? image;
  final String? redirectUrl;
  final int? esmId;
  final int? engineId;
  final bool? blnDeleted;
  final String? dtCreated;
  final String? dtModified;
  final String? dtDeleted;

  EngineDetailsSponsor({
    this.sponsoredId,
    this.sponsorName,
    this.image,
    this.redirectUrl,
    this.esmId,
    this.engineId,
    this.blnDeleted,
    this.dtCreated,
    this.dtModified,
    this.dtDeleted,
  });

  factory EngineDetailsSponsor.fromJson(Map<String, dynamic> json) {
    return EngineDetailsSponsor(
      sponsoredId: _toInt(json['sponsoredid']),
      sponsorName: _toStr(json['sponsername']),
      image: _toStr(json['image']),
      redirectUrl: _toStr(json['redirecturl']),
      esmId: _toInt(json['EsmId'] ?? json['esmID']),
      engineId: _toInt(json['EngineID']),
      blnDeleted: _toBool(json['blnDeleted']),
      dtCreated: _toStr(json['dtCreated']),
      dtModified: _toStr(json['dtModified']),
      dtDeleted: _toStr(json['dtDeleted']),
    );
  }
}

class EngineDetailsFavorite {
  final int? totalCount;
  EngineDetailsFavorite({this.totalCount});
  factory EngineDetailsFavorite.fromJson(Map<String, dynamic> json) =>
      EngineDetailsFavorite(totalCount: _toInt(json['TotalCount']));
}

// Compatibility aliases for generated model naming.
// Keeps existing app code working while allowing usage with requested names.
typedef WorkSheetDetailsDataModel = EngineDetailsResponse;
typedef EngineDetailsModel = EngineDetailsResponse;
/// Legacy / alternate name for [EngineDetailsResponse] (engine specification details payload).
typedef EngineSpecificationDetailsModel = EngineDetailsResponse;
typedef Data = EngineDetailsData;
typedef History = EngineDetailsHistory;
typedef Head = EngineDetailsHead;
typedef Block = EngineDetailsBlock;
typedef Crank = EngineDetailsCrank;
typedef CRod = EngineDetailsCRod;
typedef Cam = EngineDetailsCam;
typedef TuneUp = EngineDetailsTuneUp;
typedef Torque = EngineDetailsTorque;
typedef Note = Map<String, dynamic>;
typedef Graphics = EngineDetailsGraphic;
typedef Castings = EngineDetailsCasting;
typedef Articles = EngineDetailsArticles;
typedef Favorite = EngineDetailsFavorite;
