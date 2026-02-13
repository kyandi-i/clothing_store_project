import 'package:flutter/material.dart';
import 'home/home_screen.dart';
import 'inventory/inventory_screen.dart';
import 'cashier/cashier_screen.dart';
import 'history/history_screen.dart';
import 'settings/settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  
  final List<Widget> _pages = [
    const HomeScreen(),
    const InventoryScreen(),
    const CashierScreen(),
    const HistoryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, 
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '主页'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: '库存'),
          BottomNavigationBarItem(icon: Icon(Icons.add_shopping_cart), label: '收银'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: '订单记录'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: '设置'),
        ],
      ),
    );
  }
}