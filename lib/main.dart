import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'firebase_options.dart'; 
import 'models.dart';
import 'table_screen.dart';
import 'order_screen.dart';
import 'menu_screen.dart';
import 'history_screen.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  // 1. Khởi tạo hệ thống
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Chạy ứng dụng với Device Preview (Xem giả lập điện thoại trên trình duyệt)
  runApp(
    DevicePreview(
      enabled: true, 
      builder: (context) => const FoodOrderApp(), 
    ),
  );
}

class FoodOrderApp extends StatelessWidget {
  const FoodOrderApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Cấu hình bắt buộc để Device Preview hoạt động
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const MainHomeScreen(),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> with TickerProviderStateMixin {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<FoodItem> menu = [];
  List<TableModel> tables = [];
  List<OrderRecord> orderHistory = [];
  List<UserModel> users = [];

  TableModel? selectedTable;
  UserModel? currentUser;
  TabController? _tabController;
  bool isLoading = true; // Trạng thái tải dữ liệu từ Cloud

  @override
  void initState() {
    super.initState();
    _loadDataFromCloud();
  }

  // --- TẢI DỮ LIỆU TỪ FIREBASE ---
  Future<void> _loadDataFromCloud() async {
    try {
      final menuSnap = await _db.collection('menu').get();
      final tableSnap = await _db.collection('tables').get();
      final historySnap = await _db.collection('history').orderBy('time', descending: true).get();
      final userSnap = await _db.collection('users').get();

      setState(() {
        menu = menuSnap.docs.map((d) => FoodItem.fromMap(d.data())).toList();
        
        if (tableSnap.docs.isNotEmpty) {
          tables = tableSnap.docs.map((d) => TableModel.fromMap(d.data())).toList();
        } else {
          tables = List.generate(8, (i) => TableModel(id: "$i", name: "Bàn ${i + 1}"));
          for (var t in tables) { _db.collection('tables').doc(t.id).set(t.toMap()); }
        }

        orderHistory = historySnap.docs.map((d) => OrderRecord.fromMap(d.data())).toList();

        if (userSnap.docs.isNotEmpty) {
          users = userSnap.docs.map((d) => UserModel.fromMap(d.data())).toList();
        } else {
          final admin = UserModel(username: "admin", password: "123", role: "admin");
          users = [admin];
          _db.collection('users').doc(admin.username).set(admin.toMap());
        }
        isLoading = false; 
      });
    } catch (e) {
      debugPrint("Lỗi kết nối Firebase: $e");
    }
  }

  void _initTabController() {
    int tabLength = (currentUser?.role == 'admin') ? 4 : 3;
    _tabController = TabController(length: tabLength, vsync: this);
  }

  Future<void> _syncTable(TableModel table) async {
    await _db.collection('tables').doc(table.id).set(table.toMap());
  }

  // --- QUẢN LÝ NHÂN VIÊN ---
  void _showAddStaffDialog() {
    final u = TextEditingController();
    final p = TextEditingController();
    showDialog(context: context, builder: (c) => AlertDialog(
      title: const Text("Thêm Nhân Viên"),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: u, decoration: const InputDecoration(labelText: "Tên đăng nhập")),
        TextField(controller: p, decoration: const InputDecoration(labelText: "Mật khẩu"), obscureText: true),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text("HỦY")),
        ElevatedButton(onPressed: () async {
          if (u.text.isNotEmpty && p.text.isNotEmpty) {
            final newUser = UserModel(username: u.text, password: p.text, role: 'staff');
            await _db.collection('users').doc(newUser.username).set(newUser.toMap());
            setState(() { users.add(newUser); });
            if (mounted) Navigator.pop(c);
          }
        }, child: const Text("LƯU")),
      ],
    ));
  }

  void _manageStaff() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Quản lý tài khoản"),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, i) => ListTile(
                      title: Text(users[i].username),
                      subtitle: Text("Quyền: ${users[i].role}"),
                      trailing: users[i].role == 'admin' ? null : IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await _db.collection('users').doc(users[i].username).delete();
                          setState(() { users.removeAt(i); });
                          setDialogState(() {});
                        },
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ElevatedButton.icon(
                  onPressed: _showAddStaffDialog, 
                  icon: const Icon(Icons.add), 
                  label: const Text("Thêm Nhân Viên")
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- NGHIỆP VỤ BÁN HÀNG ---
  void _confirmOrdering() async {
    if (selectedTable == null) return;
    setState(() {
      selectedTable!.isBooked = selectedTable!.cart.isNotEmpty;
      _syncTable(selectedTable!); 
      selectedTable = null;
      _tabController?.animateTo(0);
    });
  }

  void _finalPayment(TableModel table) async {
    double total = 0;
    table.cart.forEach((id, qty) {
      final item = menu.firstWhere((m) => m.id == id, orElse: () => FoodItem(id: "0", name: "", price: 0));
      total += item.price * qty;
    });
    if (total == 0) return;

    final newRecord = OrderRecord(time: DateTime.now(), totalAmount: total, tableName: table.name);
    await _db.collection('history').add(newRecord.toMap());
    
    setState(() {
      orderHistory.insert(0, newRecord);
      table.cart = {};
      table.isBooked = false;
      _syncTable(table);
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thanh toán thành công!")));
  }

  void _moveTableLogic(TableModel fromTable) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Chuyển ${fromTable.name} sang:"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: tables.where((t) => !t.isBooked).map((t) => ListTile(
              title: Text(t.name),
              onTap: () async {
                setState(() {
                  t.cart = Map<String, int>.from(fromTable.cart);
                  t.isBooked = true;
                  fromTable.cart = {};
                  fromTable.isBooked = false;
                });
                await _syncTable(t);
                await _syncTable(fromTable);
                if (mounted) Navigator.pop(ctx);
              },
            )).toList(),
          ),
        ),
      ),
    );
  }

  void _showAddFoodDialog() {
    final n = TextEditingController();
    final p = TextEditingController();
    showDialog(context: context, builder: (c) => AlertDialog(
      title: const Text("Thêm món mới"),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: n, decoration: const InputDecoration(labelText: "Tên món")),
        TextField(controller: p, decoration: const InputDecoration(labelText: "Giá"), keyboardType: TextInputType.number),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text("HỦY")),
        ElevatedButton(onPressed: () async {
          final newItem = FoodItem(id: DateTime.now().millisecondsSinceEpoch.toString(), name: n.text, price: double.parse(p.text));
          await _db.collection('menu').doc(newItem.id).set(newItem.toMap());
          setState(() { menu.add(newItem); });
          if (mounted) Navigator.pop(c);
        }, child: const Text("LƯU")),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Hiện màn hình chờ khi đang tải Cloud
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.orange)));
    }

    if (currentUser == null) {
      return Scaffold(
        body: LoginView(
            users: users,
            onLogin: (u) {
              setState(() {
                currentUser = u;
                _initTabController();
              });
            }),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF8C00), Color(0xFFFF4500)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          selectedTable == null ? "ANH EM CỘT ĐÌNH" : "BÀN: ${selectedTable!.name}",
          style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
        ),
        actions: [
          if (currentUser?.role == 'admin')
            IconButton(icon: const Icon(Icons.manage_accounts, color: Colors.white), onPressed: _manageStaff),
          IconButton(icon: const Icon(Icons.logout, color: Colors.white), onPressed: () => setState(() => currentUser = null)),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            const Tab(icon: Icon(Icons.grid_view), text: "SƠ ĐỒ BÀN"),
            const Tab(icon: Icon(Icons.add_shopping_cart), text: "ĐẶT MÓN"),
            const Tab(icon: Icon(Icons.restaurant_menu), text: "MENU"),
            if (currentUser?.role == 'admin') const Tab(icon: Icon(Icons.analytics), text: "THỐNG KÊ"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tìm đến đoạn này trong main.dart và cập nhật:
TableScreen(
  tables: tables,
  menu: menu,
  isAdmin: currentUser?.role == 'admin', // Truyền quyền admin vào
  onSelectTable: (t) { setState(() => selectedTable = t); _tabController?.animateTo(1); },
  onMoveTable: _moveTableLogic,
  onPayment: _finalPayment,
  onAddTable: _addNewTable,    // Truyền hàm thêm
  onDeleteTable: _deleteTable, // Truyền hàm xóa
),
          selectedTable == null
              ? const Center(child: Text("Chọn bàn ở Sơ đồ bàn trước"))
              : OrderScreen(
                  menu: menu, cart: selectedTable!.cart, tableName: selectedTable!.name,
                  onUpdateCart: (id, qty) {
                    setState(() {
                      final newCart = Map<String, int>.from(selectedTable!.cart);
                      if (qty > 0) { newCart[id] = qty; } else { newCart.remove(id); }
                      selectedTable!.cart = newCart;
                    });
                  },
                  onConfirmOrder: _confirmOrdering,
                ),
          MenuScreen(
            menu: menu, 
            onDelete: (i) async {
              await _db.collection('menu').doc(menu[i].id).delete();
              setState(() { menu.removeAt(i); });
            }, 
            onAdd: _showAddFoodDialog
          ),
          if (currentUser?.role == 'admin') HistoryScreen(history: orderHistory),
        ],
      ),
    );
  }
  // --- QUẢN LÝ BÀN (DÀNH CHO ADMIN) ---
void _addNewTable() async {
  // Tạo ID ngẫu nhiên dựa trên thời gian
  String newId = DateTime.now().millisecondsSinceEpoch.toString();
  int nextNumber = tables.length + 1;
  TableModel newTable = TableModel(id: newId, name: "Bàn $nextNumber");

  await _db.collection('tables').doc(newId).set(newTable.toMap());
  setState(() {
    tables.add(newTable);
  });
}

void _deleteTable(TableModel table) async {
  if (table.isBooked) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Không thể xóa bàn đang có khách!")),
    );
    return;
  }

  await _db.collection('tables').doc(table.id).delete();
  setState(() {
    tables.removeWhere((t) => t.id == table.id);
  });
}
}

class LoginView extends StatelessWidget {
  final List<UserModel> users;
  final Function(UserModel) onLogin;
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  LoginView({super.key, required this.users, required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [Color(0xFFFF8C00), Color(0xFFFF4500)],
              begin: Alignment.topCenter)),
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.restaurant_menu, size: 60, color: Colors.deepOrange),
                const SizedBox(height: 16),
                const Text("ANH EM CỘT ĐÌNH",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                const SizedBox(height: 24),
                TextField(controller: userCtrl, decoration: const InputDecoration(labelText: "Tài khoản", border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: passCtrl, decoration: const InputDecoration(labelText: "Mật khẩu", border: OutlineInputBorder()), obscureText: true),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white),
                      onPressed: () {
                        try {
                          final user = users.firstWhere((u) => u.username == userCtrl.text && u.password == passCtrl.text);
                          onLogin(user);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sai tài khoản hoặc mật khẩu!")));
                        }
                      },
                      child: const Text("ĐĂNG NHẬP")),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}