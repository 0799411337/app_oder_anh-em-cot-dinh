import 'package:flutter/material.dart';
import 'models.dart';

class OrderScreen extends StatefulWidget {
  final List<FoodItem> menu;
  final Map<String, int> cart;
  final String tableName;
  final Function(String, int) onUpdateCart;
  final VoidCallback onConfirmOrder;

  const OrderScreen({
    super.key,
    required this.menu,
    required this.cart,
    required this.tableName,
    required this.onUpdateCart,
    required this.onConfirmOrder,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String searchQuery = "";
  bool isAddingNew = false; // Biến kiểm soát: true = hiện menu đầy đủ, false = chỉ hiện món đã đặt

  @override
  Widget build(BuildContext context) {
    // Logic lọc danh sách món ăn
    List<FoodItem> displayMenu;
    
    if (isAddingNew || widget.cart.isEmpty) {
      // Nếu đang bấm nút "+" HOẶC bàn chưa có món nào -> Hiện toàn bộ menu (có kèm tìm kiếm)
      displayMenu = widget.menu.where((item) {
        return item.name.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    } else {
      // Chế độ mặc định: Chỉ hiện những món đã có trong giỏ hàng (qty > 0)
      displayMenu = widget.menu.where((item) => widget.cart.containsKey(item.id)).toList();
    }

    return Scaffold(
      // Sử dụng FloatingActionButton làm nút "+" riêng biệt
      floatingActionButton: !isAddingNew && widget.cart.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => setState(() => isAddingNew = true),
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("GỌI THÊM MÓN", style: TextStyle(color: Colors.white)),
            )
          : null,
      body: Column(
        children: [
          // Chỉ hiện thanh tìm kiếm khi đang chọn món mới
          if (isAddingNew || widget.cart.isEmpty)
            _buildSearchBar()
          else
            _buildHeaderSummary(),

          Expanded(
            child: displayMenu.isEmpty
                ? _buildEmptyState()
                : GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: displayMenu.length,
                    itemBuilder: (context, i) {
                      final item = displayMenu[i];
                      final qty = widget.cart[item.id] ?? 0;
                      return _buildFoodCard(item, qty);
                    },
                  ),
          ),
          
          if (isAddingNew) 
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextButton.icon(
                onPressed: () => setState(() => isAddingNew = false),
                icon: const Icon(Icons.arrow_back),
                label: const Text("Quay lại danh sách đã đặt"),
              ),
            ),

          _buildBottomAction(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: TextField(
        onChanged: (v) => setState(() => searchQuery = v),
        decoration: InputDecoration(
          hintText: "Tìm món để gọi thêm...",
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildHeaderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue.withOpacity(0.1),
      child: const Row(
        children: [
          Icon(Icons.shopping_bag_outlined, color: Colors.blue),
          SizedBox(width: 10),
          Text("DANH SÁCH MÓN ĐÃ ĐẶT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Chưa có món nào được chọn"),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => setState(() => isAddingNew = true),
            child: const Text("Xem thực đơn ngay"),
          )
        ],
      ),
    );
  }

  // --- Các Widget _buildFoodCard và _buildBottomAction giữ nguyên như code trước ---
  // (Tôi lược bớt cho gọn, bạn giữ lại phần thiết kế cũ của bạn)
  Widget _buildFoodCard(FoodItem item, int qty) {
     return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item.name, 
               textAlign: TextAlign.center,
               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          Text("${item.price.toInt()}đ", 
               style: const TextStyle(color: Colors.deepOrange, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 28),
                onPressed: () => widget.onUpdateCart(item.id, qty - 1),
              ),
              Text("$qty", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.orange, size: 28),
                onPressed: () => widget.onUpdateCart(item.id, qty + 1),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBottomAction() {
    double total = 0;
    widget.cart.forEach((id, qty) {
      final item = widget.menu.firstWhere((m) => m.id == id, orElse: () => FoodItem(id: '0', name: '', price: 0));
      total += item.price * qty;
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Tổng: ${total.toInt()}đ", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
          ElevatedButton(
            onPressed: total > 0 ? widget.onConfirmOrder : null,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
            child: const Text("XÁC NHẬN"),
          )
        ],
      ),
    );
  }
}