import 'dart:convert';
import 'package:app_shop/screens/checkout_screen.dart';
import 'package:app_shop/screens/confirm_register_screen.dart';
import 'package:app_shop/screens/forgot_password_screen.dart';
import 'package:app_shop/screens/product_detail_screen.dart';
import 'package:app_shop/screens/register_screen.dart';
// ignore: unused_import
import 'package:app_shop/screens/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 📦 Screens
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_result_screen.dart';
import 'screens/products_screen.dart';
import 'screens/new_products_screen.dart';
import 'screens/sale_screen.dart';
import 'screens/about_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/voucher_wallet_screen.dart';
import 'screens/my_orders_screen.dart';
import 'screens/lucky_wheel_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final userJson = prefs.getString('user');

  runApp(LATNApp(
    isLoggedIn: token != null && userJson != null,
    userJson: userJson,
  ));
}

class LATNApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? userJson;

  const LATNApp({
    super.key,
    this.isLoggedIn = false,
    this.userJson,
  });

  @override
  Widget build(BuildContext context) {
    final userName = (isLoggedIn && userJson != null)
        ? (jsonDecode(userJson!)['name'] ?? 'Khách hàng')
        : 'Khách hàng';

    return MaterialApp(
      onGenerateRoute: (settings) {
  // ví dụ: "/product/cmgxkr4hv00avtmp8mds9y5kd"
  if (settings.name != null && settings.name!.startsWith('/product/')) {
    final productId = settings.name!.split('/product/').last;
    return MaterialPageRoute(
      builder: (_) => ProductDetailScreen(productId: productId),
    );
  }

  // nếu không khớp, trả về null để fallback
  return null;
},

      title: 'LATN Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.amber,
        ),
      ),

// 🧭 Toàn bộ route của app
routes: {
  '/login': (_) => const LoginScreen(),
  '/cart': (_) => const CartScreen(),
  '/wishlist': (_) => const WishlistScreen(),
  '/profile': (context) => const ProfileScreen(),
  '/search': (_) => const SearchResultScreen(keyword: ''),
  '/products': (_) => const ProductsScreen(),
  '/new': (_) => const NewProductsScreen(),
  '/sale': (_) => const SaleScreen(),
  '/about': (_) => const AboutScreen(),
  '/contact': (_) => const ContactScreen(),
  '/voucher-wallet': (_) => const VoucherWalletScreen(),
  '/my-orders': (_) => const MyOrdersScreen(),
  '/lucky-wheel': (_) => const LuckyWheelScreen(),
'/register': (_) => const RegisterScreen(),
'/forgot-password': (_) => const ForgotPasswordScreen(),
'/confirm-register': (ctx) {
  final email = ModalRoute.of(ctx)!.settings.arguments as String?;
  return ConfirmRegisterScreen(email: email ?? '');
},


'/checkout': (_) => const CheckoutScreen(),
'/order-detail': (ctx) {
  // fallback an toàn nếu mở thẳng route này mà thiếu id
  return const Scaffold(
    body: Center(child: Text('Thiếu orderId')),
  );
},
  // ✅ Thêm route ProductDetail
  '/product': (_) {
    // trường hợp mở không có id
    return const Scaffold(
      body: Center(child: Text('Không có sản phẩm được chọn.')),
    );
  },
},


      // 🔥 Trang khởi đầu
      home: isLoggedIn
          ? MainScreen(userName: userName)
          : const LoginScreen(),
    );
  }
}
