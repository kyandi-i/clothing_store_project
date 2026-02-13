import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.model.dart';
import '../../providers/store_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('库存管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () => _openScanner(context),
          ),
        ],
      ),
      body: store.products.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: store.products.length,
              itemBuilder: (context, index) {
                final product = store.products[index];
                return _buildProductCard(context, product);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(context),
        label: const Text('新增商品'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
    );
  }

  
  Widget _buildProductCard(BuildContext context, Product product) {
    bool isLowStock = product.stock <= 5; 

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showProductDialog(context, product: product),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isLowStock ? Colors.red.shade50 : Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: isLowStock ? Colors.red : Colors.indigo,
                ),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '货号: ${product.id}  颜色: ${product.color}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    if (isLowStock)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('库存紧张', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '￥${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '库存: ${product.stock}',
                    style: TextStyle(
                      color: isLowStock ? Colors.red : Colors.grey,
                      fontWeight: isLowStock ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text('仓库空空如也', style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  
void _showProductDialog(BuildContext context, {Product? product}) {
    
    final idController = TextEditingController(text: product?.id ?? '');
    final nameController = TextEditingController(text: product?.name ?? '');
    final colorController = TextEditingController(text: product?.color ?? '');
    final costController = TextEditingController(text: product?.costPrice.toString() ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final stockController = TextEditingController(text: product?.stock.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product == null ? '新增商品' : '编辑商品'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: idController, decoration: const InputDecoration(labelText: '货号/条码'), enabled: product == null),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: '名称/型号')),
              TextField(controller: colorController, decoration: const InputDecoration(labelText: '颜色')),
              TextField(controller: costController, decoration: const InputDecoration(labelText: '进货价'), keyboardType: TextInputType.number),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: '零售价'), keyboardType: TextInputType.number),
              TextField(controller: stockController, decoration: const InputDecoration(labelText: '库存数量'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              final newProduct = Product(
                id: idController.text,
                name: nameController.text,
                color: colorController.text,
                costPrice: double.tryParse(costController.text) ?? 0.0,
                price: double.tryParse(priceController.text) ?? 0.0,
                stock: int.tryParse(stockController.text) ?? 0,
                updateTime: DateTime.now(),
              );
              Provider.of<StoreProvider>(context, listen: false).addOrUpdateProduct(newProduct);
              Navigator.pop(context);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _openScanner(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: MobileScanner(
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String code = barcodes.first.rawValue ?? "";
              Navigator.pop(context); 
              
              _showProductDialog(context, product: Product(
                id: code, name: '', color: '', costPrice: 0, price: 0, stock: 0, updateTime: DateTime.now()
              ));
            }
          },
        ),
      ),
    );
  }
}