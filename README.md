# 服装店管理系统

这是一个基于 **Flutter** 开发的轻量级、高颜值服装店单店管理应用。它集成了库存管理、扫码收银、数据统计及备份功能，旨在通过移动端设备提升小微服装店的经营效率。

## 核心亮点

* **现代感 UI 设计**：基于 Material 3 规范，配合渐变色卡片与流线型布局，提供极佳的交互体验。
* **全自动化逻辑**：收银开单后自动计算利润并即时扣减库存，确保账货一致。
* **双模式录入**：支持手机摄像头扫描条形码和手动搜索关键词录入商品。
* **本地安全存储**：采用 SQLite 数据库，数据完全存储在本地，无需联网即可使用。
* **数据自由迁移**：支持 CSV 格式导出与导入，方便进行数据备份或在 Excel 中编辑。

---

## 技术架构

本应用遵循清晰的 **Provider + SQLite** 架构设计：

| 维度 | 技术实现 |
| --- | --- |
| **开发框架** | Flutter 3.x (Dart) |
| **状态管理** | `provider` (ChangeNotifier 模式) |
| **本地数据库** | `sqflite` (SQLite) |
| ** UI 规范** | Material 3 Design |
| **硬件调用** | `mobile_scanner` (摄像头扫码) |
| **数据处理** | `csv`, `path_provider`, `share_plus` |

---

## 功能模块详情

### 1. 首页：经营看板

* **实时统计**：利用 `Provider` 的响应式机制，即时显示今日总销售额与总利润。
* **快捷入口**：提供核心功能的快速跳转通道。

### 2. 库存管理：进销存基石

* **商品画像**：记录货号、名称、颜色、进价、零售价及库存。
* **智能预警**：库存低于 5 件时自动触发**红色高亮提醒**，防止断货。
* **扫码录入**：扫描衣服吊牌条码，快速调取或建立档案。

### 3. 收银台：高效开单

* **购物车模式**：支持多商品累加，支持手动修改销售数量。
* **库存校验**：收银过程中实时校验剩余库存，防止超卖。
* **利润预估**：在结算前即可看到本笔订单的预期获利情况。

### 4. 订单历史：财务追溯

* **详细记录**：按时间倒序排列所有历史订单。
* **明细回溯**：点击任意订单可查看当时销售的具体商品清单。

### 5. 系统设置：数据安全

* **CSV 备份**：一键将全库商品信息导出为 CSV 文件，支持通过微信、邮件分享。
* **一键恢复**：支持选择备份文件重新导入，实现数据批量迁移。

---

## 项目结构指南

```text
lib/
├── db/                # 数据库底层封装 (DatabaseHelper)
├── models/            # 数据模型 (Product, Order, Item)
├── providers/         # 业务逻辑大管家 (StoreProvider)
├── screens/           # UI 界面
│   ├── home/          # 首页看板
│   ├── inventory/     # 库存列表与弹窗
│   ├── cashier/       # 收银购物车
│   ├── history/       # 订单列表
│   └── settings/      # 备份与导出
└── main.dart          # 程序入口与全局主题配置

```

---

## 核心代码逻辑展示：自动扣减库存

应用中最核心的业务逻辑位于 `StoreProvider` 的 `checkout` 方法中：

```dart
// 结算核心逻辑
Future<void> checkout(OrderRecord order) async {
  // 1. 持久化订单到本地数据库
  await DatabaseHelper.instance.insertOrder(order);

  // 2. 遍历订单项，动态更新商品库存
  for (var item in order.items) {
    final product = await DatabaseHelper.instance.getProduct(item.productId);
    if (product != null) {
      product.stock -= item.quantity; // 扣减库存
      await DatabaseHelper.instance.updateProduct(product); // 写回数据库
    }
  }

  // 3. 通知全局 UI 刷新数据
  await fetchProducts();
  await fetchOrders();
}

```