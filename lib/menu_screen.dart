import 'package:flutter/material.dart';
import 'models.dart';

class MenuScreen extends StatelessWidget {
  final List<FoodItem> menu;
  final Function(int) onDelete;
  final Function() onAdd;

  const MenuScreen({super.key, required this.menu, required this.onDelete, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final List<Color> itemColors = [Colors.red, Colors.orange, Colors.blue, Colors.green, Colors.purple];

    return Scaffold(
      body: ListView.separated(
        padding: const EdgeInsets.all(10),
        itemCount: menu.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(
              menu[index].name,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                color: itemColors[index % itemColors.length], // Chữ màu xen kẽ
                fontSize: 18
              ),
            ),
            subtitle: Text("${menu[index].price.toInt()}đ", style: const TextStyle(fontSize: 16)),
            trailing: IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.red),
              onPressed: () => onDelete(index),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: onAdd,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}