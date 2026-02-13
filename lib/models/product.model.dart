class Product {
  final String id;          // 货号/条码 (作为唯一标识)
  final String name;        // 型号/名称
  final String color;       // 颜色
  final double costPrice;   // 进货价
  final double price;       // 零售价
  int stock;                // 库存数量
  final DateTime updateTime;// 最后修改时间

  Product({
    required this.id,
    required this.name,
    required this.color,
    required this.costPrice,
    required this.price,
    required this.stock,
    required this.updateTime,
  });

  // 将对象转为 Map，用于存入数据库
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color,
      'costPrice': costPrice,
      'price': price,
      'stock': stock,
      'updateTime': updateTime.toIso8601String(),
    };
  }

  // 从数据库读取 Map 转为对象
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      costPrice: map['costPrice'],
      price: map['price'],
      stock: map['stock'],
      updateTime: DateTime.parse(map['updateTime']),
    );
  }
}