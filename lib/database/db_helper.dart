import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('youssef_elarishy_pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        barcode TEXT,
        category_name TEXT NOT NULL DEFAULT 'عام',
        unit TEXT NOT NULL DEFAULT 'وحدة',
        cost_price REAL NOT NULL DEFAULT 0.0,
        sale_price REAL NOT NULL DEFAULT 0.0,
        stock_qty REAL NOT NULL DEFAULT 0.0,
        min_stock REAL NOT NULL DEFAULT 5.0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_type TEXT NOT NULL,
        total_amount REAL NOT NULL,
        customer_name TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        unit TEXT NOT NULL,
        qty REAL NOT NULL,
        unit_price REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE
      )
    ''');

    final defaultCategories = [
      'أسمنت وخرسانة',
      'حديد تسليح',
      'سباكة',
      'كهرباء',
      'دهانات',
      'أدوات ومهمات',
    ];
    for (final cat in defaultCategories) {
      await db.insert('categories', {'name': cat});
    }
  }

  Future<List>> getCategories() async {
    final db = await instance.database;
    return await db.query('categories', orderBy: 'id ASC');
  }

  Future<int> addCategory(String name) async {
    final db = await instance.database;
    return await db.insert(
      'categories',
      {'name': name.trim()},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List>> getProducts({String? category}) async {
    final db = await instance.database;
    if (category != null && category.isNotEmpty && category != 'الكل') {
      return await db.query(
        'products',
        where: 'category_name = ?',
        whereArgs: [category],
        orderBy: 'name ASC',
      );
    }
    return await db.query('products', orderBy: 'name ASC');
  }

  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await instance.database;
    return await db.insert('products', product);
  }

  Future<int> updateProduct(int id, Map<String, dynamic> product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> createSaleInvoice({
    required double totalAmount,
    required List> items,
    String? customerName,
    String? notes,
  }) async {
    final db = await instance.database;
    final now = DateTime.now().toIso8601String();

    return await db.transaction((txn) async {
      final invoiceId = await txn.insert('invoices', {
        'invoice_type': 'sale',
        'total_amount': totalAmount,
        'customer_name': customerName,
        'notes': notes,
        'created_at': now,
      });

      for (final item in items) {
        final qty = (item['qty'] as num).toDouble();
        final unitPrice = (item['unit_price'] as num).toDouble();
        final productId = item['product_id'] as int?;

        await txn.insert('invoice_items', {
          'invoice_id': invoiceId,
          'product_id': productId,
          'product_name': item['product_name'],
          'unit': item['unit'] ?? 'وحدة',
          'qty': qty,
          'unit_price': unitPrice,
          'line_total': qty * unitPrice,
        });

        if (productId != null) {
          await txn.rawUpdate('''
            UPDATE products
            SET stock_qty = CASE WHEN stock_qty - ? < 0 THEN 0 ELSE stock_qty - ? END,
                updated_at = ?
            WHERE id = ?
          ''', [qty, qty, now, productId]);
        }
      }

      return invoiceId;
    });
  }
}
