import 'dart:convert';
import 'dart:io';

import 'package:pcfitment/model/lang_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

class DatabaseHelperNew {
  static const dbName = 'pcFitment.db';
  static const dbVersion = 22;
  static const multipleUserTable = 'multipleUserTable';
  static const langTable = 'langTable';

  static const columnId = 'id';
  static const columnLoginUserName = 'username';
  static const columnLoginUserEmail = 'useremail';
  static const columnLoginUserPassword = 'password';
  static const columnLoginUserId = 'userid';

  static const columnLangKey = 'TextContent';
  static const columnLangCode = 'DefaultLanguageCode';
  static const columnLangValue = 'Translated';

  DatabaseHelperNew._privateConstructor();

  static final DatabaseHelperNew instance =
      DatabaseHelperNew._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = join(directory.path, dbName);
    return await openDatabase(path, version: dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createUserTable(db);
    await _createLangTable(db);
  }

  Future<void> _createUserTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS $multipleUserTable (
      $columnId INTEGER PRIMARY KEY,
      $columnLoginUserName TEXT NOT NULL,
      $columnLoginUserEmail TEXT NOT NULL,
      $columnLoginUserPassword TEXT NOT NULL,
      $columnLoginUserId TEXT NOT NULL
    )
  ''');
  }

  Future<int> insertUser(Map<String, dynamic> row) async {
    Database db = await instance.database;
    Map<String, dynamic> encryptedRow = _encryptData(row); // Encrypt the data
    return await db.insert(
      multipleUserTable,
      encryptedRow,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> encryptedData =
        await db.query(multipleUserTable);
    return encryptedData
        .map((e) => _decryptData(e))
        .toList(); // Decrypt the data
  }

  Future<int> updateUser(Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row[columnId];
    Map<String, dynamic> encryptedRow = _encryptData(row); // Encrypt the data
    return await db.update(
      multipleUserTable,
      encryptedRow,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteUser(int id) async {
    Database db = await instance.database;
    return await db.delete(
      multipleUserTable,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTable(String tableName) async {
    Database db = await instance.database;
    await db.rawQuery('DELETE FROM $tableName');
  }

  Future<List<Map<String, dynamic>>> getUserByUserId(String userId) async {
    Database db = await instance.database;
    return await db.query(multipleUserTable,
        where: '$columnLoginUserId = ?', whereArgs: [userId]);
  }

  static Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  Future<bool> tableExists() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='$multipleUserTable'");
    return tables.isNotEmpty;
  }

  Future<void> _createLangTable(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS $langTable (
      $columnLangKey TEXT NOT NULL,
      $columnLangCode TEXT NOT NULL,
      $columnLangValue TEXT NOT NULL
    )
  ''');
  }

  Future<void> insertLang(List<LangModel> textContents) async {
    Database db = await instance.database;
    Batch batch = db.batch();
    for (var content in textContents) {
      batch.insert(
        langTable,
        _encryptLangData(content.toJson()), // Encrypt the data before insertion
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<LangModel>> getLang() async {
    final List<Map<String, dynamic>> maps = await _database!.query(langTable);
    return maps
        .map((e) => _decryptLangData(e))
        .toList(); // Decrypt the data after retrieval
  }

  Map<String, dynamic> _encryptData(Map<String, dynamic> data) {
    // Simple encryption using base64 encoding
    return data.map((key, value) {
      if (value is String) {
        return MapEntry(key, base64.encode(utf8.encode(value)));
      }
      return MapEntry(key, value);
    });
  }

  Map<String, dynamic> _decryptData(Map<String, dynamic> data) {
    // Simple decryption using base64 decoding
    return data.map((key, value) {
      if (value is String) {
        return MapEntry(key, utf8.decode(base64.decode(value)));
      }
      return MapEntry(key, value);
    });
  }

  Map<String, dynamic> _encryptLangData(Map<String, dynamic> data) {
    // Encryption using SHA-256 hashing
    final bytes = utf8.encode(jsonEncode(data));
    final hash = sha256.convert(bytes).toString();
    return {
      columnLangKey: hash,
      columnLangCode: data[columnLangCode],
      columnLangValue: data[columnLangValue]
    };
  }

  LangModel _decryptLangData(Map<String, dynamic> data) {
    // Decryption using SHA-256 hashing
    //final hash = data[columnLangKey];
    final decodedData =
        jsonDecode(utf8.decode(base64.decode(data[columnLangValue])));
    return LangModel(
      textContent: decodedData['textContent'],
      defaultLanguageCode: decodedData['defaultLanguageCode'],
      translated: decodedData['translated'],
    );
  }
}
