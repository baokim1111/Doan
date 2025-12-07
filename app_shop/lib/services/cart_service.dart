import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';
import '../models/cart.dart';
import '../models/cart_item.dart';

class CartService {
  /// 🧩 Tạo header có token
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// 🧩 Helper tạo URL
  static Uri _u(String endpoint) => Uri.parse('${ApiConfig.baseUrl}$endpoint');

  // ==================================================
  // 🛒 LẤY GIỎ HÀNG
  // ==================================================
  static Future<Cart> getCart() async {
    final res = await http.get(_u('/cart'), headers: await _headers());

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return Cart.fromJson(data);
    } else {
      throw Exception('❌ Lỗi tải giỏ hàng: ${res.body}');
    }
  }

  /// 🟢 Trả về danh sách item trong giỏ
  static Future<List<CartItem>> getCartItems() async {
    final cart = await getCart();
    return cart.items;
  }

  // ==================================================
  // ➕ THÊM SẢN PHẨM VÀO GIỎ
  // ==================================================
  static Future<bool> addItem({
    required String variantId,
    int quantity = 1,
  }) async {
    final body = jsonEncode({
      'variantId': variantId,
      'quantity': quantity,
    });

    final res = await http.post(
      _u('/cart/items'), // ✅ đúng route (items)
      headers: await _headers(),
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return true;
    } else {
      throw Exception('❌ Lỗi thêm vào giỏ: ${res.body}');
    }
  }

  // ==================================================
  // 🔄 CẬP NHẬT SỐ LƯỢNG SẢN PHẨM
  // ==================================================
  static Future<bool> updateQuantity(String itemId, int quantity) async {
    final body = jsonEncode({'quantity': quantity});

    final res = await http.patch(
      _u('/cart/items/$itemId'), // ✅ đúng route
      headers: await _headers(),
      body: body,
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception('❌ Lỗi cập nhật số lượng: ${res.body}');
    }
  }

  // ==================================================
  // ❌ XOÁ 1 SẢN PHẨM KHỎI GIỎ
  // ==================================================
  static Future<bool> removeItem(String itemId) async {
    final res = await http.delete(
      _u('/cart/items/$itemId'), // ✅ đúng route
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception('❌ Lỗi xoá sản phẩm: ${res.body}');
    }
  }

  // ==================================================
  // 🧹 XOÁ TOÀN BỘ GIỎ
  // ==================================================
  static Future<bool> clearCart() async {
    final res = await http.delete(
      _u('/cart/clear'), // ✅ đúng route
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      return true;
    } else {
      throw Exception('❌ Lỗi xoá toàn bộ giỏ: ${res.body}');
    }
  }

  // ==================================================
  // 🎁 THÊM SẢN PHẨM MIỄN PHÍ (route backend có sẵn)
  // ==================================================
  static Future<bool> addFreeProduct(String productId) async {
    final res = await http.post(
      _u('/cart/free/$productId'), // ✅ /cart/free/:productId
      headers: await _headers(),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return true;
    } else {
      throw Exception('❌ Lỗi thêm sản phẩm miễn phí: ${res.body}');
    }
  }
}
