import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/meal_model.dart';
import '../models/cart_item_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // In-memory lists for Web fallback
  final List<MealModel> _webMeals = [];
  final List<CartItemModel> _webCart = [];
  List<String> _webCategories = ['الكل', 'إفطار', 'غداء', 'عشاء', 'نباتي'];
  List<String> _webTags = ['صحي', 'خالي من الجلوتين', 'عالي البروتين', 'كيتو'];
  final Map<String, String> _webSettings = {
    'greeting': 'ماذا تشتهي اليوم؟',
    'banners': '[]'
  };
  final List<Map<String, dynamic>> _webOrders = [];

  // Notifiers for Badges
  final cartCountNotifier = ValueNotifier<int>(0);
  final favoritesCountNotifier = ValueNotifier<int>(0);

  DatabaseHelper._init();

  Future<void> initCounts() async {
    await _updateCartCount();
    await _updateFavoritesCount();
  }

  Future<Database> get database async {
    if (kIsWeb) throw UnsupportedError('SQLite is not used on Web in this mode.');
    if (_database != null) return _database!;
    _database = await _initDB('meals_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE meals ADD COLUMN isFavorite INTEGER NOT NULL DEFAULT 0');
      await _createCartTable(db);
    }
    if (oldVersion < 3) {
      await _createCategoriesAndTagsTables(db);
    }
    if (oldVersion < 4) {
      await _createSettingsAndOrdersTables(db);
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE meals (
  id $idType,
  name $textType,
  imageUrl $textType,
  rating $realType,
  calories $integerType,
  prepTime $integerType,
  difficulty $textType,
  isVegan $integerType,
  isHealthy $integerType,
  isFavorite $integerType,
  ingredients $textType,
  instructions $textType,
  tags $textType
)
''');
    await _createCartTable(db);
    await _createCategoriesAndTagsTables(db);
    await _createSettingsAndOrdersTables(db);
  }

  Future _createCartTable(Database db) async {
    await db.execute('''
CREATE TABLE cart_items (
  id TEXT PRIMARY KEY,
  mealId TEXT NOT NULL,
  mealName TEXT NOT NULL,
  imageUrl TEXT NOT NULL,
  price REAL NOT NULL,
  quantity INTEGER NOT NULL
)
''');
  }

  Future _createCategoriesAndTagsTables(Database db) async {
    await db.execute('CREATE TABLE categories (name TEXT PRIMARY KEY)');
    await db.execute('CREATE TABLE tags (name TEXT PRIMARY KEY)');
    
    // Insert defaults
    for (var cat in ['الكل', 'إفطار', 'غداء', 'عشاء', 'نباتي']) {
      await db.insert('categories', {'name': cat});
    }
    for (var tag in ['صحي', 'خالي من الجلوتين', 'عالي البروتين', 'كيتو']) {
      await db.insert('tags', {'name': tag});
    }
  }

  Future _createSettingsAndOrdersTables(Database db) async {
    await db.execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)');
    await db.execute('''
CREATE TABLE orders (
  id TEXT PRIMARY KEY,
  customerName TEXT,
  phone TEXT,
  time TEXT,
  status TEXT,
  total REAL,
  items TEXT
)
''');
    await db.insert('settings', {'key': 'greeting', 'value': 'ماذا تشتهي اليوم؟'});
    await db.insert('settings', {'key': 'banners', 'value': '[]'});
  }

  // --- Settings --- //
  Future<String> getSetting(String key, String defaultValue) async {
    if (kIsWeb) return _webSettings[key] ?? defaultValue;
    final db = await instance.database;
    final result = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (result.isNotEmpty) {
      return result.first['value'] as String;
    }
    return defaultValue;
  }

  Future<void> saveSetting(String key, String value) async {
    if (kIsWeb) {
      _webSettings[key] = value;
      return;
    }
    final db = await instance.database;
    await db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- Orders --- //
  Future<List<Map<String, dynamic>>> getOrders() async {
    if (kIsWeb) return List.from(_webOrders.reversed);
    final db = await instance.database;
    final result = await db.query('orders', orderBy: 'time DESC');
    return result;
  }

  Future<void> addOrder(Map<String, dynamic> order) async {
    if (kIsWeb) {
      _webOrders.add(order);
      return;
    }
    final db = await instance.database;
    await db.insert('orders', order);
  }

  Future<void> updateOrderStatus(String id, String status) async {
    if (kIsWeb) {
      final index = _webOrders.indexWhere((o) => o['id'] == id);
      if (index != -1) _webOrders[index]['status'] = status;
      return;
    }
    final db = await instance.database;
    await db.update('orders', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  // --- Categories & Tags --- //
  Future<List<String>> getCategories() async {
    if (kIsWeb) return List.from(_webCategories);
    final db = await instance.database;
    final result = await db.query('categories');
    return result.map((json) => json['name'] as String).toList();
  }

  Future<void> addCategory(String name) async {
    if (kIsWeb) {
      if (!_webCategories.contains(name)) _webCategories.add(name);
      return;
    }
    final db = await instance.database;
    await db.insert('categories', {'name': name}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> deleteCategory(String name) async {
    if (kIsWeb) {
      _webCategories.remove(name);
      return;
    }
    final db = await instance.database;
    await db.delete('categories', where: 'name = ?', whereArgs: [name]);
  }

  Future<List<String>> getTags() async {
    if (kIsWeb) return List.from(_webTags);
    final db = await instance.database;
    final result = await db.query('tags');
    return result.map((json) => json['name'] as String).toList();
  }

  Future<void> addTag(String name) async {
    if (kIsWeb) {
      if (!_webTags.contains(name)) _webTags.add(name);
      return;
    }
    final db = await instance.database;
    await db.insert('tags', {'name': name}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> deleteTag(String name) async {
    if (kIsWeb) {
      _webTags.remove(name);
      return;
    }
    final db = await instance.database;
    await db.delete('tags', where: 'name = ?', whereArgs: [name]);
  }

  // --- Meals & Favorites --- //
  Future<void> insertMeal(MealModel meal) async {
    if (kIsWeb) {
      final index = _webMeals.indexWhere((m) => m.id == meal.id);
      if (index >= 0) {
        _webMeals[index] = meal;
      } else {
        _webMeals.add(meal);
      }
      return;
    }
    final db = await instance.database;
    await db.insert('meals', meal.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MealModel>> getAllMeals() async {
    if (kIsWeb) return List.from(_webMeals);
    final db = await instance.database;
    final result = await db.query('meals');
    return result.map((json) => MealModel.fromMap(json)).toList();
  }

  Future<List<MealModel>> getFavoriteMeals() async {
    if (kIsWeb) return _webMeals.where((m) => m.isFavorite).toList();
    final db = await instance.database;
    final result = await db.query('meals', where: 'isFavorite = ?', whereArgs: [1]);
    return result.map((json) => MealModel.fromMap(json)).toList();
  }

  Future<void> deleteMeal(String id) async {
    if (kIsWeb) {
      _webMeals.removeWhere((m) => m.id == id);
      return;
    }
    final db = await instance.database;
    await db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorite(String id, bool isCurrentlyFavorite) async {
    if (kIsWeb) {
      final index = _webMeals.indexWhere((m) => m.id == id);
      if (index >= 0) {
        final m = _webMeals[index];
        _webMeals[index] = MealModel(
          id: m.id, name: m.name, imageUrl: m.imageUrl, rating: m.rating,
          calories: m.calories, prepTime: m.prepTime, difficulty: m.difficulty,
          isVegan: m.isVegan, isHealthy: m.isHealthy, isFavorite: !m.isFavorite,
          ingredients: m.ingredients, instructions: m.instructions, tags: m.tags,
        );
      }
      _updateFavoritesCount();
      return;
    }
    final db = await instance.database;
    await db.update('meals', {'isFavorite': isCurrentlyFavorite ? 0 : 1}, where: 'id = ?', whereArgs: [id]);
    _updateFavoritesCount();
  }

  Future<void> _updateFavoritesCount() async {
    if (kIsWeb) {
      favoritesCountNotifier.value = _webMeals.where((m) => m.isFavorite).length;
      return;
    }
    final db = await instance.database;
    final result = await db.query('meals', where: 'isFavorite = ?', whereArgs: [1]);
    favoritesCountNotifier.value = result.length;
  }

  // --- Cart --- //
  Future<void> insertCartItem(CartItemModel item) async {
    if (kIsWeb) {
      final index = _webCart.indexWhere((c) => c.mealId == item.mealId);
      if (index >= 0) {
        _webCart[index] = CartItemModel(
          id: _webCart[index].id, mealId: item.mealId, mealName: item.mealName,
          imageUrl: item.imageUrl, price: item.price, quantity: _webCart[index].quantity + item.quantity,
        );
      } else {
        _webCart.add(item);
      }
      _updateCartCount();
      return;
    }
    final db = await instance.database;
    await db.insert('cart_items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    _updateCartCount();
  }

  Future<List<CartItemModel>> getCartItems() async {
    if (kIsWeb) return List.from(_webCart);
    final db = await instance.database;
    final result = await db.query('cart_items');
    return result.map((json) => CartItemModel.fromMap(json)).toList();
  }

  Future<void> updateCartItemQuantity(String id, int quantity) async {
    if (kIsWeb) {
      if (quantity <= 0) {
        _webCart.removeWhere((c) => c.id == id);
      } else {
        final index = _webCart.indexWhere((c) => c.id == id);
        if (index >= 0) {
          final c = _webCart[index];
          _webCart[index] = CartItemModel(
            id: c.id, mealId: c.mealId, mealName: c.mealName,
            imageUrl: c.imageUrl, price: c.price, quantity: quantity,
          );
        }
      }
      _updateCartCount();
      return;
    }
    final db = await instance.database;
    if (quantity <= 0) {
      await db.delete('cart_items', where: 'id = ?', whereArgs: [id]);
    } else {
      await db.update('cart_items', {'quantity': quantity}, where: 'id = ?', whereArgs: [id]);
    }
    _updateCartCount();
  }

  Future<void> deleteCartItem(String id) async {
    if (kIsWeb) {
      _webCart.removeWhere((c) => c.id == id);
      _updateCartCount();
      return;
    }
    final db = await instance.database;
    await db.delete('cart_items', where: 'id = ?', whereArgs: [id]);
    _updateCartCount();
  }

  Future<void> clearCart() async {
    if (kIsWeb) {
      _webCart.clear();
      _updateCartCount();
      return;
    }
    final db = await instance.database;
    await db.delete('cart_items');
    _updateCartCount();
  }

  Future<void> _updateCartCount() async {
    if (kIsWeb) {
      cartCountNotifier.value = _webCart.fold(0, (sum, item) => sum + item.quantity);
      return;
    }
    final db = await instance.database;
    final result = await db.rawQuery('SELECT SUM(quantity) as total FROM cart_items');
    final total = result.first['total'] as int?;
    cartCountNotifier.value = total ?? 0;
  }
}
