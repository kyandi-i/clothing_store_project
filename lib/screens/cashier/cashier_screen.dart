import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../../models/product.model.dart';
import '../../models/order.model.dart';
import '../../providers/store_provider.dart';


class CartItem {
  Product product;
  int quantity;
  double sellPrice;
  CartItem({required this.product, this.quantity = 1, required this.sellPrice});
}

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  List<CartItem> _cart = [];

  double get _totalAmount => _cart.fold(0, (sum, item) => sum + (item.sellPrice * item.quantity));
  double get _totalProfit => _cart.fold(0, (sum, item) => sum + ((item.sellPrice - item.product.costPrice) * item.quantity));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('收银开单'),
        actions: [
          IconButton(icon: const Icon(Icons.search_rounded), onPressed: () => _showManualAddDialog(context)),
          IconButton(icon: const Icon(Icons.qr_code_scanner_rounded), onPressed: () => _scanAndAdd(context)),
        ],
      ),
      body: Column(
        children: [
          // 1. 顶部状态提示
          if (_cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: Colors.indigo.withOpacity(0.05),
              child: Center(child: Text('已选 ${_cart.length} 种商品', style: const TextStyle(color: Colors.indigo, fontSize: 12))),
            ),

          // 2. 购物车列表
          Expanded(
            child: _cart.isEmpty
                ? _buildEmptyCart()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _cart.length,
                    itemBuilder: (context, index) => _buildCartItem(index),
                  ),
          ),

          // 3. 悬浮结算底栏
          _buildCheckoutBar(),
        ],
      ),
    );
  }

  // --- 购物车单项组件 ---
  Widget _buildCartItem(int index) {
    final item = _cart[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('单价: ￥${item.sellPrice}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                ],
              ),
            ),
            // 数量选择器
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: () => setState(() => item.quantity > 1 ? item.quantity-- : _cart.removeAt(index)),
                  ),
                  Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: () {
                      if (item.quantity < item.product.stock) {
                        setState(() => item.quantity++);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('超出库存范围')));
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildCheckoutBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('合计金额', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  Text('￥${_totalAmount.toStringAsFixed(2)}', 
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.indigo)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('预计利润', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text('￥${_totalProfit.toStringAsFixed(2)}', 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _cart.isEmpty ? null : () => _submitOrder(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: const Text('立即结算', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('等待添加商品...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  // --- 逻辑处理方法 ---

  // 扫码并加入购物车
  void _scanAndAdd(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: 400,
        child: MobileScanner(
          onDetect: (capture) {
            final barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final code = barcodes.first.rawValue ?? "";
              Navigator.pop(context);
              _addProductToCart(code);
            }
          },
        ),
      ),
    );
  }
  void _showManualAddDialog(BuildContext context) {
    final store = Provider.of<StoreProvider>(context, listen: false);
    List<Product> searchResults = List.from(store.products); // 初始显示全部商品

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // 使用 StatefulBuilder 让弹窗内的列表能实时刷新
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('选择商品'),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: '输入货号或名称搜索...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          searchResults = store.products
                              .where((p) =>
                                  p.name.contains(value) ||
                                  p.id.contains(value))
                              .toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: searchResults.length,
                        itemBuilder: (context, index) {
                          final p = searchResults[index];
                          return ListTile(
                            title: Text(p.name),
                            subtitle: Text('货号: ${p.id}  库存: ${p.stock}'),
                            trailing: Text('￥${p.price}'),
                            onTap: () {
                              _addProductToCart(p.id); 
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
              ],
            );
          },
        );
      },
    );
  }
  // 根据货号查库并加入列表
  void _addProductToCart(String code) {
    final store = Provider.of<StoreProvider>(context, listen: false);
    // 在现有库存中找
    try {
      final product = store.products.firstWhere((p) => p.id == code);
      if (product.stock <= 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('该商品库存为0，无法售卖')));
        return;
      }

      setState(() {
        // 如果购物车已有，加数量；没有则新增
        int index = _cart.indexWhere((item) => item.product.id == code);
        if (index >= 0) {
          if (_cart[index].quantity < product.stock) {
            _cart[index].quantity++;
          }
        } else {
          _cart.add(CartItem(product: product, sellPrice: product.price));
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('未找到该商品，请先录入库存')));
    }
  }

  // 提交订单
  void _submitOrder(BuildContext context) async {
    final store = Provider.of<StoreProvider>(context, listen: false);

    // 生成订单明细
    final List<OrderItem> items = _cart
        .map(
          (item) => OrderItem(
            productId: item.product.id,
            productName: item.product.name,
            quantity: item.quantity,
            sellPrice: item.sellPrice,
            costPrice: item.product.costPrice,
          ),
        )
        .toList();

    // 创建订单记录
    final order = OrderRecord(
      id: const Uuid().v4().substring(0, 8).toUpperCase(), 
      totalPrice: _totalAmount,
      totalProfit: _totalProfit,
      date: DateTime.now(),
      items: items,
    );

    // 调用 Provider 的结算逻辑
    await store.checkout(order);

    // 提示并重置
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('开单成功！库存已更新')));
      setState(() {
        _cart = [];
      });
    }
  }
}

// 一个简单的封装按钮，防止重复输入
class SMaterialButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final double minWidth;
  final double height;
  const SMaterialButton({
    super.key,
    required this.child,
    this.onPressed,
    required this.color,
    required this.minWidth,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      color: color,
      disabledColor: Colors.grey,
      minWidth: minWidth,
      height: height,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: child,
    );
  }
}
