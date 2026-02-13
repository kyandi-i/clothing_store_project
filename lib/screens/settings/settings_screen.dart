import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart'; 
import 'package:share_plus/share_plus.dart';       
import 'package:file_picker/file_picker.dart';      
import 'package:intl/intl.dart';
import '../../providers/store_provider.dart';
import '../../models/product.model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('系统设置')),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          _buildSectionHeader('数据管理'),
          ListTile(
            leading: const Icon(Icons.download, color: Colors.blue),
            title: const Text('导出库存数据 (CSV)'),
            subtitle: const Text('备份数据到手机或发送给微信好友'),
            onTap: () => _exportData(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload_file, color: Colors.orange),
            title: const Text('导入库存数据 (CSV)'),
            subtitle: const Text('从备份文件恢复商品信息'),
            onTap: () => _importData(context),
          ),
          
          const SizedBox(height: 20),
          _buildSectionHeader('关于'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('版本号'),
            trailing: Text('1.0.0'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
    );
  }

  // --- 导出逻辑 ---
  Future<void> _exportData(BuildContext context) async {
    final store = Provider.of<StoreProvider>(context, listen: false);
    final products = store.products;

    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('没有数据可导出')));
      return;
    }

    // 1. 准备 CSV 数据头
    List<List<dynamic>> rows = [
      ["货号", "名称", "颜色", "进货价", "零售价", "库存"]
    ];

    // 2. 填充数据
    for (var p in products) {
      rows.add([p.id, p.name, p.color, p.costPrice, p.price, p.stock]);
    }

    // 3. 转换为 CSV 字符串
    String csvData = const ListToCsvConverter().convert(rows);

    // 4. 保存到临时文件
    final directory = await getApplicationDocumentsDirectory();
    final dateStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final path = "${directory.path}/库存备份_$dateStr.csv";
    final file = File(path);
    await file.writeAsString(csvData);

    // 5. 调用系统分享
    await Share.shareXFiles([XFile(path)], text: '这是我的服装店库存备份');
  }

  
  Future<void> _importData(BuildContext context) async {
    try {
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        final csvString = await file.readAsString();
        
      
        List<List<dynamic>> rows = const CsvToListConverter().convert(csvString);

        if (rows.length < 2) return; // 只有表头或为空

        int successCount = 0;
        final store = Provider.of<StoreProvider>(context, listen: false);

        // 
        for (int i = 1; i < rows.length; i++) {
          final row = rows[i];
          
          if (row.length < 6) continue;

          final product = Product(
            id: row[0].toString(),
            name: row[1].toString(),
            color: row[2].toString(),
            costPrice: double.tryParse(row[3].toString()) ?? 0,
            price: double.tryParse(row[4].toString()) ?? 0,
            stock: int.tryParse(row[5].toString()) ?? 0,
            updateTime: DateTime.now(),
          );

          await store.addOrUpdateProduct(product);
          successCount++;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('成功导入 $successCount 条商品数据'))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入失败: $e'))
      );
    }
  }
}