
//database_helper.dart humari central database file hogi.
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  //- DatabaseHelper._init() – private constructor call karta hai.
  //Database Sqlite database ka type hai
  //? ka matlab hai iski value initially null ho sakti hai.
  //_database private variable hai
  static Database? _database;

  DatabaseHelper._init(); //_init ke start mein underscore _ ka matlab private hai.
  //Is constructor ko class ke bahar se directly call nahi kar sakte.
  // Hum ise apne instance ke through call kar rahe hain.

  //Is getter ka kaam database provide karna hoga.

  Future<Database> get database async {
    //check karta hai ke database pehle se available hai ya nahi.
    if (_database != null) {
      //existing database return karta hai.
      return _database!;
    }

    _database = await _initDB('hostel_bite.db');
    //_initDB database initialize karne wala method hoga.
    //hostel_bite.db humari database file ka naam hai.
    //await database initialize hone ka wait karega.
    //_database mein database connection store ho jayega.

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    //getDatabasesPath() SQLite database ke liye device ka default folder path deta hai.
    //dbPath mein database folder ka path store hoga.
    final path = join(dbPath, fileName); //join path package ka function hai.
    //dbPath database folder ka path hai.
    //fileName humari database file ka naam hai (hostel_bite.db).
    // path mein dono combine hokar complete file path ban jayega.

    return await openDatabase(
      // openDatabase SQLite database ko open karta hai.
      path, //path batata hai database file kahan hai.
      version: 5, //database ki version hai.
      onCreate: _createDB, //ab call hoga jab database pehli baar create hoga
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _insertDefaultMeals(db);
        }

        if (oldVersion < 3) {
          await db.execute(
              'ALTER TABLE menu_items ADD COLUMN halfPrice REAL NOT NULL DEFAULT 0'
          );

          await db.execute(
              'ALTER TABLE menu_items ADD COLUMN fullPrice REAL NOT NULL DEFAULT 0'
          );

          await db.execute(
              'ALTER TABLE menu_items ADD COLUMN familyPrice REAL NOT NULL DEFAULT 0'
          );

          // Purane meals ki Full price preserve karna
          await db.execute(
              'UPDATE menu_items SET fullPrice = price'
          );
        }

        if (oldVersion < 4) {
          await db.execute(
            "ALTER TABLE menu_items ADD COLUMN ingredients TEXT NOT NULL DEFAULT ''",
          );

          await db.execute(
            "ALTER TABLE menu_items ADD COLUMN prepTime TEXT NOT NULL DEFAULT ''",
          );
        }

        // Version 5: Orders table mein deliveryAddress add karna.
        if (oldVersion < 5) {
          await db.execute(
            "ALTER TABLE orders ADD COLUMN deliveryAddress TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    //Future<void> ka matlab method koi value return nahi karega.
    //Database db mein database connection milega.
    //int version database version receive karega.
    // - async asynchronous database operations ke liye hai.

    await db.execute('''
      CREATE TABLE menu_items(
        id TEXT PRIMARY KEY,
        chefId TEXT,
        chefName TEXT,
        category TEXT,
        name TEXT,
        description TEXT,
        ingredients TEXT NOT NULL DEFAULT '',
        prepTime TEXT NOT NULL DEFAULT '',
        price REAL,
        
        halfPrice REAL NOT NULL DEFAULT 0,
        fullPrice REAL NOT NULL DEFAULT 0,
        familyPrice REAL NOT NULL DEFAULT 0,
        imageUrl TEXT,
        isAvailable INTEGER,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        customerId TEXT,
        chefId TEXT,
        items TEXT,
        subtotal REAL,
        deliveryMethod TEXT,
        notes TEXT,
        status TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        deliveryAddress TEXT NOT NULL DEFAULT ''
      )
    ''');

    // Favourites table customer ki favourite meals locally save karegi.
    // AUTOINCREMENT ka matlab hai SQLite khud next ID generate karega.
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId TEXT,
        mealId TEXT,
        UNIQUE(customerId, mealId)
      )
    ''');

    await _insertDefaultMeals(db);
  }

  //Default meals database mein insert karne ka method.
  Future<void> _insertDefaultMeals(Database db) async {
    final defaultMeals = [
      {
        'id': 'meal_1',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Desi',
        'name': 'Chicken Karahi',
        'description': 'Traditional homemade chicken karahi',
        'price': 1200.0,
        'imageUrl': 'karahi.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'meal_2',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Desi',
        'name': 'Chicken Biryani',
        'description': 'Delicious homemade chicken biryani',
        'price': 450.0,
        'imageUrl': 'biryani.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'meal_3',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Chinese',
        'name': 'Chowmein',
        'description': 'Homemade vegetable chowmein',
        'price': 500.0,
        'imageUrl': 'chowmein.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'meal_4',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Fast Food',
        'name': 'Sandwich',
        'description': 'Fresh homemade sandwich',
        'price': 350.0,
        'imageUrl': 'sandwich.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'meal_5',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Desi',
        'name': 'Chicken Qorma',
        'description': 'Traditional homemade chicken qorma',
        'price': 900.0,
        'imageUrl': 'qorma.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      {
        'id': 'meal_6',
        'chefId': 'chef_demo',
        'chefName': 'Home Chef',
        'category': 'Desi',
        'name': 'Daal Chawal',
        'description': 'Homemade daal',
        'price': 250.0,
        'imageUrl': 'daal.jpg',
        'isAvailable': 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    ];

    for (final meal in defaultMeals) {
      await db.insert(
        'menu_items',
        meal,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  //Future<int> database operation complete hone par inserted row ka ID return karega.

  //1st crud operation CREATE (menu_item table) ka
  Future<int> insertMenuItem(Map<String, dynamic> data) async {
    final db =
    await database; // await database – database connection provide karega.

    return await db.insert('menu_items', data);
    //- db.insert() – meal ko menu_items table mein save karega.
  }

  //2nd crud opertion READ(get) YA FETCH KARNA (menu_item table) ka
  Future<List<Map<String, dynamic>>> getMenuItems() async {
    final db = await database;
    return await db.query('menu_items');
  }

  //3rd crud operation UPDATE (menu_item table) ka
  Future<int> updateMenuItem(
      String id, //jis meal ko update karna hai uski ID.
      Map<String, dynamic> data, //data meal ki updated information.
      ) async {
    final db = await database;

    return await db.update(
      //db.update SQLite ka Update operation.
      'menu_items',
      data,
      where: 'id = ?', //puri line batata hai ke kis record ko update karna hai.
      whereArgs: [id], //- question mark ? ki jagah actual ID provide karta hai.
    );
  }

  //4th crud operation DELETE (menu_item table) ka
  Future<int> deleteMenuItem(String id) async {
    final db = await database;
    return await db.delete('menu_items', where: 'id = ?', whereArgs: [id]);
  }

  //1st Crud operation CREATE (order table) ka

  Future<int> insertOrder(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert('orders', data);
  }

  //2nd Crud operation READ (Fetch) getname se (order table) ka

  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;
    return await db.query('orders');
  }

  //3rd Crud operation UPDATE (order table) ka

  Future<int> updateOrderStatus(String id, String status) async {
    final db = await database;

    return await db.update(
      'orders',
      {
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id= ?',
      whereArgs: [id],
    );
  }

  //1st Crud operation CREATE (favorite table) ka
  Future<int> insertFavorite(Map<String, dynamic> data) async {
    final db = await database;

    return await db.insert(
      'favorites',
      data,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  //2nd Crud operation READ (Fetch) getname se (favorites table) ka

  Future<List<Map<String, dynamic>>> getFavorites(String customerId) async {
    final db = await database;

    return await db.query(
      'favorites',
      where: 'customerId= ?',
      whereArgs: [customerId],
    );
  }

  //3rd Crud operation DELETE (favorites table) ka

  Future<int> deleteFavorite(String customerId, String mealId) async {
    final db = await database;

    return await db.delete(
      'favorites',
      where: 'customerId = ? AND mealId = ?',
      whereArgs: [customerId, mealId],
    );
  }
}
