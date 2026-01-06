import 'package:flutter/material.dart';
import 'models.dart';

class LoginScreen extends StatefulWidget {
  final List<UserModel> users;
  final Function(UserModel) onLoginSuccess;

  const LoginScreen({super.key, required this.users, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void _login() {
    try {
      final user = widget.users.firstWhere(
        (u) => u.username == userCtrl.text && u.password == passCtrl.text);
      widget.onLoginSuccess(user);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sai tài khoản hoặc mật khẩu!"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFFF8C00), Color(0xFFFF4500)], begin: Alignment.topCenter)
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(30),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("ĐĂNG NHẬP HỆ THỐNG", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange)),
                  const SizedBox(height: 20),
                  TextField(controller: userCtrl, decoration: const InputDecoration(labelText: "Tên đăng nhập", prefixIcon: Icon(Icons.person))),
                  TextField(controller: passCtrl, decoration: const InputDecoration(labelText: "Mật khẩu", prefixIcon: Icon(Icons.lock)), obscureText: true),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                      child: const Text("ĐĂNG NHẬP"),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}