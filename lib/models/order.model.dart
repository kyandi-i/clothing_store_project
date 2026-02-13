import 'dart:convert';

// 订单明细项（辅助类）
class OrderItem {
  final String productId; // 关联的商品ID
  final String productName;
  final int quantity;     // 购买数量
  final double sellPrice; // 实际售出单价
  final double costPrice; // 当时的进货价 (用于计算利润)

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.sellPrice,
    required this.costPrice,
  });
  
  // 序列化用于存储
  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'quantity': quantity,
    'sellPrice': sellPrice,
    'costPrice': costPrice,
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    productId: map['productId'],
    productName: map['productName'],
    quantity: map['quantity'],
    sellPrice: map['sellPrice'],
    costPrice: map['costPrice'],
  );
}

class OrderRecord {
  final String id;          // 订单编号
  final double totalPrice;  // 总金额
  final double totalProfit; // 总利润
  final DateTime date;      // 交易时间
  final List<OrderItem> items; // 商品明细

  OrderRecord({
    required this.id,
    required this.totalPrice,
    required this.totalProfit,
    required this.date,
    required this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'totalPrice': totalPrice,
      'totalProfit': totalProfit,
      'date': date.toIso8601String(),
      'items': jsonEncode(items.map((e) => e.toMap()).toList()), // 列表转JSON字符串存入数据库
    };
  }

  factory OrderRecord.fromMap(Map<String, dynamic> map) {
    return OrderRecord(
      id: map['id'],
      totalPrice: map['totalPrice'],
      totalProfit: map['totalProfit'],
      date: DateTime.parse(map['date']),
      items: (jsonDecode(map['items']) as List).map((e) => OrderItem.fromMap(e)).toList(),
    );
  }
}