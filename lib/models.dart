class FoodItem {
  String id;
  String name;
  double price;
  FoodItem({required this.id, required this.name, required this.price});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'price': price};
  factory FoodItem.fromMap(Map<String, dynamic> map) => FoodItem(
    id: map['id'], name: map['name'], price: map['price'].toDouble());
}

class TableModel {
  String id;
  String name;
  Map<String, int> cart; 
  bool isBooked;

  TableModel({required this.id, required this.name, Map<String, int>? cart, this.isBooked = false}) 
    : this.cart = cart ?? {};

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'cart': cart, 'isBooked': isBooked};
  factory TableModel.fromMap(Map<String, dynamic> map) => TableModel(
    id: map['id'], 
    name: map['name'], 
    cart: Map<String, int>.from(map['cart'] ?? {}), 
    isBooked: map['isBooked'] ?? false
  );
}

class OrderRecord {
  DateTime time;
  double totalAmount;
  String tableName;
  OrderRecord({required this.time, required this.totalAmount, required this.tableName});

  Map<String, dynamic> toMap() => {'time': time.toIso8601String(), 'totalAmount': totalAmount, 'tableName': tableName};
  factory OrderRecord.fromMap(Map<String, dynamic> map) => OrderRecord(
    time: DateTime.parse(map['time']), 
    totalAmount: map['totalAmount'].toDouble(),
    tableName: map['tableName'] ?? "Bàn ẩn danh"
  );
}

class UserModel {
  String username;
  String password;
  String role; // 'admin' hoặc 'staff'

  UserModel({required this.username, required this.password, required this.role});

  Map<String, dynamic> toMap() => {'username': username, 'password': password, 'role': role};
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    username: map['username'], password: map['password'], role: map['role']);
}