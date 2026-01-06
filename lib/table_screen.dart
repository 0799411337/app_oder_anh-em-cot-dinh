import 'package:flutter/material.dart';
import 'models.dart';

class TableScreen extends StatelessWidget {
  final List<TableModel> tables;
  final List<FoodItem> menu;
  final bool isAdmin; // Nhận biến quyền admin
  final Function(TableModel) onSelectTable;
  final Function(TableModel) onMoveTable;
  final Function(TableModel) onPayment;
  final VoidCallback onAddTable; // Hàm thêm bàn
  final Function(TableModel) onDeleteTable; // Hàm xóa bàn

  const TableScreen({
    super.key,
    required this.tables,
    required this.menu,
    required this.isAdmin,
    required this.onSelectTable,
    required this.onMoveTable,
    required this.onPayment,
    required this.onAddTable,
    required this.onDeleteTable,
  });

  double _calculateTotal(TableModel table) {
    double total = 0;
    table.cart.forEach((id, qty) {
      final item = menu.firstWhere((m) => m.id == id, orElse: () => FoodItem(id: "0", name: "", price: 0));
      total += item.price * qty;
    });
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      // NÚT THÊM BÀN (+) CHỈ HIỆN KHI LÀ ADMIN
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: onAddTable,
              backgroundColor: Colors.deepOrange,
              child: const Icon(Icons.add, color: Colors.white, size: 30),
            )
          : null,
      body: GridView.builder(
        padding: const EdgeInsets.all(15),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
        itemCount: tables.length,
        itemBuilder: (context, index) {
          final table = tables[index];
          final total = _calculateTotal(table);
          return GestureDetector(
            onTap: () => _handleTableTap(context, table),
            child: Container(
              decoration: BoxDecoration(
                color: table.isBooked ? Colors.redAccent : Colors.green[500],
                borderRadius: BorderRadius.circular(15),
                boxShadow: [if (table.isBooked) const BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 3))],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(table.isBooked ? Icons.restaurant : Icons.table_bar, color: Colors.white, size: 30),
                  Text(table.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  if (table.isBooked) ...[
                    const Text("ĐANG NGỒI", style: TextStyle(color: Colors.white70, fontSize: 9)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(4)),
                      child: Text("${total.toInt()}đ",
                          style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold, fontSize: 11)),
                    )
                  ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _handleTableTap(BuildContext context, TableModel table) {
    // Nếu bàn trống, cho phép Admin chọn xóa hoặc vào đặt món
    if (!table.isBooked) {
      if (isAdmin) {
        _showAdminTableOption(context, table);
      } else {
        onSelectTable(table);
      }
    } else {
      // Bàn đang có khách
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text("QUẢN LÝ ${table.name.toUpperCase()}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.list_alt, color: Colors.blue),
                title: const Text("Món ăn đã đặt"),
                onTap: () { Navigator.pop(context); onSelectTable(table); },
              ),
              ListTile(
                leading: const Icon(Icons.sync_alt, color: Colors.orange),
                title: const Text("Đổi bàn"),
                onTap: () { Navigator.pop(context); onMoveTable(table); },
              ),
              ListTile(
                leading: const Icon(Icons.payments, color: Colors.green),
                title: const Text("Thanh toán hóa đơn"),
                onTap: () { Navigator.pop(context); onPayment(table); },
              ),
              if (isAdmin) // NÚT XÓA BÀN DÀNH CHO ADMIN
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text("Xóa bàn này khỏi hệ thống", style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    onDeleteTable(table);
                  },
                ),
            ],
          ),
        ),
      );
    }
  }

  // Option phụ cho bàn trống khi là Admin
  void _showAdminTableOption(BuildContext context, TableModel table) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_shopping_cart, color: Colors.green),
              title: Text("Mở bàn mới (${table.name})"),
              onTap: () { Navigator.pop(context); onSelectTable(table); },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Xóa bàn này"),
              onTap: () { Navigator.pop(context); onDeleteTable(table); },
            ),
          ],
        ),
      ),
    );
  }
}