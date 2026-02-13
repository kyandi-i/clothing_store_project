import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/store_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    

    return Scaffold(
      
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('数据概览'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            const Text(
              "你好，店长 👋",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              "今日经营状况",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            
            Row(
              children: [
                _buildDataCard(
                  context,
                  '今日销售额',
                  '￥${store.todaySales.toStringAsFixed(2)}',
                  [const Color(0xFF6366F1), const Color(0xFF4F46E5)], 
                  Icons.trending_up,
                ),
                const SizedBox(width: 16),
                _buildDataCard(
                  context,
                  '今日利润',
                  '￥${store.todayProfit.toStringAsFixed(2)}',
                  [const Color(0xFF10B981), const Color(0xFF059669)], 
                  Icons.payments_outlined,
                ),
              ],
            ),
            const SizedBox(height: 30),

            
            const Text(
              '快捷功能',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildQuickButton(context, '收银开单', Icons.add_shopping_cart, Colors.orange, 2),
                _buildQuickButton(context, '库存管理', Icons.inventory_2_rounded, Colors.blue, 1),
                _buildQuickButton(context, '销售明细', Icons.assignment_rounded, Colors.purple, 3),
                _buildQuickButton(context, '备份导出', Icons.cloud_upload_rounded, Colors.teal, 4),
              ],
            ),
          ],
        ),
      ),
    );
  }

 
  Widget _buildDataCard(BuildContext context, String title, String value, List<Color> colors, IconData icon) {
    return Expanded(
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: Colors.white.withOpacity(0.8), size: 28),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                const SizedBox(height: 4),
                FittedBox( // 防止文字过长溢出
                  child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  
  Widget _buildQuickButton(BuildContext context, String title, IconData icon, Color color, int tabIndex) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Colors.grey.withOpacity(0.05)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}