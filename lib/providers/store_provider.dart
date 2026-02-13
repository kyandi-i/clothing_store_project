import 'package:flutter/material.dart';
import '../models/product.model.dart';
import '../models/order.model.dart';
import '../db/db_helper.dart';

class StoreProvider with ChangeNotifier {
  List<Product> _products = [];
  List<OrderRecord> _orders = [];
  
  // 提供给界面的数据
  List<Product> get products => _products;
  List<OrderRecord> get orders => _orders;

  // --- 商品管理逻辑 ---

  // 从数据库刷新商品列表
  Future<void> fetchProducts() async {
    _products = await DatabaseHelper.instance.getAllProducts();
    notifyListeners(); // 通知所有页面：数据变了，快刷新！
  }

  // 添加或更新商品
  Future<void> addOrUpdateProduct(Product product) async {
    await DatabaseHelper.instance.insertProduct(product);
    await fetchProducts(); // 更新完后刷新列表
  }

  // 删除商品
  Future<void> deleteProduct(String id) async {
    await DatabaseHelper.instance.deleteProduct(id);
    await fetchProducts();
  }

  // --- 订单与收银逻辑 ---

  // 从数据库刷新订单列表
  Future<void> fetchOrders() async {
    _orders = await DatabaseHelper.instance.getAllOrders();
    notifyListeners();
  }

  // 【核心功能】结算订单
  Future<void> checkout(OrderRecord order) async {
    // 1. 保存订单记录
    await DatabaseHelper.instance.insertOrder(order);

    // 2. 自动扣减库存
    for (var item in order.items) {
      // 先找到原商品
      final product = await DatabaseHelper.instance.getProduct(item.productId);
      if (product != null) {
        // 减少库存
        product.stock -= item.quantity;
        // 更新数据库中的商品信息
        await DatabaseHelper.instance.updateProduct(product);
      }
    }

    // 3. 刷新内存中的数据
    await fetchProducts();
    await fetchOrders();
  }

  // --- 数据统计逻辑 ---

  // 计算今日总销售额
  double get todaySales {
    final now = DateTime.now();
    return _orders
        .where((o) => o.date.year == now.year && o.date.month == now.month && o.date.day == now.day)
        .fold(0, (sum, item) => sum + item.totalPrice);
  }

  // 计算今日总利润
  double get todayProfit {
    final now = DateTime.now();
    return _orders
        .where((o) => o.date.year == now.year && o.date.month == now.month && o.date.day == now.day)
        .fold(0, (sum, item) => sum + item.totalProfit);
  }
}