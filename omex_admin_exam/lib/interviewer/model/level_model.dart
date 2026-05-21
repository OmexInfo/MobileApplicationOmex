import 'package:intl/intl.dart';

class Level {
  final String levelId;
  final String addLevels;
  final String addedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  Level({
    required this.levelId,
    required this.addLevels,
    required this.addedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Level.fromJson(Map<String, dynamic> json) {
    return Level(
      levelId: json['level_id'] as String,
      addLevels: json['add_levels'] as String,
      addedBy: json['added_by'] as String,
      createdAt: DateFormat('dd-MM-yyyy HH:mm:ss').parse(json['created_at']),
      updatedAt: DateFormat('dd-MM-yyyy HH:mm:ss').parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final formatter = DateFormat('dd-MM-yyyy HH:mm:ss');
    return {
      'level_id': levelId,
      'add_levels': addLevels,
      'added_by': addedBy,
      'created_at': formatter.format(createdAt),
      'updated_at': formatter.format(updatedAt),
    };
  }
}
