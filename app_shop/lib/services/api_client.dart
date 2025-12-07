import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

/// 🌐 ApiClient - lớp trung gian HTTP client chính của LATN Flutter App
class ApiClient {
  /// 🧭 Tạo URL từ endpoint (chuẩn cách bạn nói)
  static Uri _u(String endpoint) =>
      Uri.parse('${ApiConfig.baseUrl}$endpoint');

  /// 🔐 Header có token
  static Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// 🟢 GET
  static Future<http.Response> get(String endpoint) async {
    final res = await http.get(_u(endpoint), headers: await _authHeaders());
    _handleError(res);
    return res;
  }

  /// 🟢 POST
  static Future<http.Response> post(
      String endpoint, Map<String, dynamic> body) async {
    final res = await http.post(
      _u(endpoint),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _handleError(res);
    return res;
  }

  /// 🟢 PATCH
  static Future<http.Response> patch(
      String endpoint, Map<String, dynamic> body) async {
    final res = await http.patch(
      _u(endpoint),
      headers: await _authHeaders(),
      body: jsonEncode(body),
    );
    _handleError(res);
    return res;
  }

  /// 🟢 DELETE
  static Future<http.Response> delete(String endpoint) async {
    final res = await http.delete(_u(endpoint), headers: await _authHeaders());
    _handleError(res);
    return res;
  }

  /// ⚠️ Xử lý lỗi HTTP
  static void _handleError(http.Response res) {
    if (res.statusCode >= 400) {
      throw Exception(
        'HTTP ${res.statusCode}: ${res.reasonPhrase}\n${res.body}',
      );
    }
  }
}
