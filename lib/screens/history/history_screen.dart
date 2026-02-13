import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import '../../models/order.model.dart';
import '../../providers/store_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 监听订单数据
    final store = context.watch<StoreProvider>();
    final orders = store.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('订单记录')),
      body: orders.isEmpty
          ? const Center(child: Text('暂无订单记录'))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: const Icon(Icons.receipt_long, color: Colors.blue),
                    ),
                    title: Text('订单尾号: ${order.id.substring(order.id.length - 4)}'),
                    subtitle: Text(
                      DateFormat('yyyy-MM-dd HH:mm').format(order.date), // 格式化时间
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('￥${order.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('利润: ￥${order.totalProfit.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    onTap: () => _showOrderDetail(context, order), // 点击看详情
                  ),
                );
              },
            ),
    );
  }

  // 显示订单详情弹窗
  void _showOrderDetail(BuildContext context, OrderRecord order) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: 400,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('订单详情', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  itemCount: order.items.length,
                  itemBuilder: (context, index) {
                    final item = order.items[index];
                    return ListTile(
                      title: Text(item.productName),
                      trailing: Text('x${item.quantity}  ￥${(item.sellPrice * item.quantity).toStringAsFixed(2)}'),
                    );
                  },
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('总金额', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('￥${order.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}