import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';
import '../models/product.dart';

class WishlistService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Uri _u(String endpoint) => Uri.parse('${ApiConfig.baseUrl}$endpoint');

  /// 🩷 Lấy userId từ local storage
  static Future<String> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson == null) throw Exception('❌ Không tìm thấy thông tin người dùng');
    final user = jsonDecode(userJson);
    return user['id'].toString(); // ✅ luôn trả về string
  }

  /// 🟢 Lấy danh sách yêu thích (GET /wishlist?userId=xxx)
  static Future<List<Product>> getWishlist() async {
    final userId = await _getUserId();
    final res = await http.get(_u('/wishlist?userId=$userId'), headers: await _headers());

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      // mỗi item gồm {id, productId, userId, product: {...}}
      return list.map((e) => Product.fromJson(e['product'] ?? e)).toList();
    } else {
      throw Exception('❌ Lỗi tải danh sách yêu thích: ${res.body}');
    }
  }

  /// 🩷 Thêm vào yêu thích (POST /wishlist)
  static Future<bool> add(String productId) async {
    final userId = await _getUserId();
    final body = jsonEncode({'userId': userId, 'productId': productId});

    final res = await http.post(
      _u('/wishlist'),
      headers: await _headers(),
      body: body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) return true;
    throw Exception('❌ Lỗi thêm yêu thích: ${res.body}');
  }

  /// ❌ Xoá khỏi yêu thích (DELETE /wishlist)
  static Future<bool> remove(String productId) async {
    final userId = await _getUserId();
    final body = jsonEncode({'userId': userId, 'productId': productId});

    final res = await http.delete(
      _u('/wishlist'),
      headers: await _headers(),
      body: body,
    );

    if (res.statusCode == 200) return true;
    throw Exception('❌ Lỗi xoá yêu thích: ${res.body}');
  }

  /// 🧹 Xoá toàn bộ wishlist người dùng (nếu có endpoint này)
  static Future<bool> clear() async {
    final userId = await _getUserId();
    final res = await http.delete(
      _u('/wishlist?userId=$userId'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) return true;
    throw Exception('❌ Lỗi xoá toàn bộ wishlist: ${res.body}');
  }
}
