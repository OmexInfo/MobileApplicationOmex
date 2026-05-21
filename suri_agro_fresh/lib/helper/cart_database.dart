import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/cart_item_model.dart';

class CartDatabase {
  static final CartDatabase instance = CartDatabase._init();

  static Database? _database;

  CartDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cart.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 3, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  // Function to handle database upgrades/migrations
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Upgrade from version 1 to 2 - added billToID
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE cart ADD COLUMN billToID TEXT
      ''');
    }

    // Upgrade from version 2 to 3 - added billToName
    if (oldVersion < 3) {
      await db.execute('''
        ALTER TABLE cart ADD COLUMN billToName TEXT
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE cart (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      itemId TEXT,
      billToID TEXT,
      billToName TEXT,
      cartEntryId TEXT,
      name TEXT,
      description TEXT,
      originName TEXT,
      originId TEXT,
      totalQty INTEGER,
      salesPrice REAL,
      guidePrice TEXT,
      stockType TEXT,
      count TEXT,
      uom TEXT,
      brandName TEXT,
      brandId INTEGER,
      condition TEXT,
      conditionId INTEGER,
      tax TEXT,
      image TEXT
    )
  ''');
  }

  Future<void> insertCartItem(CartItem item) async {
    final db = await instance.database;
    final map = item.toMap();
    map.remove('id'); // ensure id is not inserted manually
    await db.insert('cart', map);
  }

  Future<void> updateCartItem(CartItem item) async {
    final db = await instance.database;
    await db.update(
      'cart',
      item.toMap(),
      where: 'itemId = ? AND originId = ? AND uom = ? AND count = ? AND billToID = ? AND billToName = ?',
      whereArgs: [item.itemId, item.originId, item.uom, item.count, item.billToID, item.billToName],
    );
  }

  Future<List<CartItem>> getCartItems() async {
    final db = await instance.database;
    final result = await db.query('cart');
    print(result);
    print("*************cart***********");
    List<CartItem> cartItems = result.map((json) => CartItem.fromMap(json)).toList();
    cartItems.forEach((item) => print(item.toMap()));
    print("*************cart***********");
    return cartItems;
  }

  Future<void> clearCart() async {
    final db = await instance.database;
    await db.delete('cart');
  }

  Future<void> deleteCartItem(CartItem item) async {
    final db = await instance.database;
    await db.delete(
      'cart',
      where: 'itemId = ? AND originId = ? AND uom = ? AND count = ? AND billToID = ? AND billToName = ?',
      whereArgs: [item.itemId, item.originId, item.uom, item.count, item.billToID, item.billToName],
    );
  }

  Future<void> removeCartItem(String productId) async {
    final db = await instance.database;
    await db.delete('cart', where: 'itemId = ?', whereArgs: [productId]);
  }

  // Optional: Get cart items grouped by billToName
  Future<Map<String, List<CartItem>>> getCartItemsGroupedByParty() async {
    final db = await instance.database;
    final result = await db.query('cart', orderBy: 'billToName');

    Map<String, List<CartItem>> grouped = {};
    for (var json in result) {
      CartItem item = CartItem.fromMap(json);
      String partyKey = item.billToName ?? 'Unknown';

      if (!grouped.containsKey(partyKey)) {
        grouped[partyKey] = [];
      }
      grouped[partyKey]!.add(item);
    }

    return grouped;
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}