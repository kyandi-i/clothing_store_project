import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.model.dart';
import '../models/order.model.dart';

class DatabaseHelper {
  // 单例模式：确保全局只有一个数据库连接，避免多头管理导致冲突
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // 获取数据库对象，如果没有初始化过，就初始化
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('clothing_store.db');
    return _database!;
  }

  // 初始化数据库路径和文件名
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // 打开数据库，如果是第一次运行，会执行 _createDB
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // 创建数据表 (相当于 Excel 的表头)
  Future _createDB(Database db, int version) async {
    // 1. 创建商品表
    // INTEGER PRIMARY KEY AUTOINCREMENT: 自增ID（虽然我们用字符串ID，但通常留一个主键）
    // 我们这里直接用 id (货号) 作为主键，要求唯一
    await db.execute('''
    CREATE TABLE products (
      id TEXT PRIMARY KEY,
      name TEXT,
      color TEXT,
      costPrice REAL,
      price REAL,
      stock INTEGER,
      updateTime TEXT
    )
    ''');

    // 2. 创建订单表
    // items 字段我们存 JSON 字符串，因为 SQLite 不支持直接存数组
    await db.execute('''
    CREATE TABLE orders (
      id TEXT PRIMARY KEY,
      totalPrice REAL,
      totalProfit REAL,
      date TEXT,
      items TEXT 
    )
    ''');
  }

  // ================= 商品相关操作 =================

  // 新增商品
  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    // ConflictAlgorithm.replace: 如果货号重复，直接覆盖旧数据
    return await db.insert(
      'products', 
      product.toMap(), 
      conflictAlgorithm: ConflictAlgorithm.replace
    );
  }

  // 根据货号查询单个商品
  Future<Product?> getProduct(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      columns: null, // null 表示查询所有列
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    } else {
      return null;
    }
  }

  // 查询所有商品 (用于库存页面)
  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    // orderBy: 'updateTime DESC' 表示按时间倒序排列，最近更新的在前面
    final result = await db.query('products', orderBy: 'updateTime DESC');
    return result.map((json) => Product.fromMap(json)).toList();
  }

  // 更新商品信息 (比如修改库存、价格)
  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // 删除商品
  Future<int> deleteProduct(String id) async {
    final db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= 订单相关操作 =================

  // 新增订单
  Future<int> insertOrder(OrderRecord order) async {
    final db = await instance.database;
    return await db.insert('orders', order.toMap());
  }

  // 查询所有订单 (用于订单记录页)
  Future<List<OrderRecord>> getAllOrders() async {
    final db = await instance.database;
    // 按日期倒序，最新的订单在最上面
    final result = await db.query('orders', orderBy: 'date DESC');
    return result.map((json) => OrderRecord.fromMap(json)).toList();
  }

  // 查询今日订单 (用于计算今日销售额和利润)
  // 我们取 date 字段以今天开头的记录
  Future<List<OrderRecord>> getTodayOrders() async {
    final db = await instance.database;
    final now = DateTime.now();
    // 格式化为 2023-10-01
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    
    final result = await db.query(
      'orders',
      where: 'date LIKE ?',
      whereArgs: ['$dateStr%'], // % 是通配符，匹配这一天任何时间的订单
    );
    return result.map((json) => OrderRecord.fromMap(json)).toList();
  }
  
  // 关闭数据库
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}