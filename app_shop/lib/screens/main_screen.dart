// ignore: unused_import
import 'dart:convert';
import 'package:app_shop/screens/about_screen.dart';
import 'package:app_shop/screens/contact_screen.dart';
import 'package:app_shop/screens/new_products_screen.dart';
import 'package:app_shop/screens/products_screen.dart';
import 'package:app_shop/screens/sale_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/header.dart';
import '../widgets/footer.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class MainScreen extends StatefulWidget {
  final String userName;
  const MainScreen({super.key, required this.userName});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

final pages = const [
  HomeScreen(),
  ProductsScreen(),        // 🛍 Sản phẩm
  NewProductsScreen(),     // 🆕 Hàng mới
  SaleScreen(),            // 💸 Sale
  AboutScreen(),           // 💬 Về chúng tôi
  ContactScreen(),         // ☎️ Liên hệ
];


  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Header(
              userName: widget.userName,
              onLogout: _logout,
            ),
            Expanded(
              child: Container(
                color: Colors.white,
                child: pages[_index],
              ),
            ),
            Footer(currentIndex: _index, onTap: (i) => setState(() => _index = i)),
          ],
        ),
      ),
    );
  }
}
