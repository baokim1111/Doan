import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';
import '../models/user.dart';

class AuthResult {
  final User user;
  final String token;
  AuthResult(this.user, this.token);
}

class AuthService {
  /// 🟢 Đăng nhập khách hàng
  Future<AuthResult> login(String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/auth/login-client');
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = jsonDecode(res.body);
      final user = User.fromJson(data['user']);
      final token = data['token'] as String? ?? '';

      // ⚠️ Chặn đăng nhập nếu không phải CUSTOMER hoặc bị khóa
      if (user.role != 'CUSTOMER') {
        throw Exception('Chỉ tài khoản khách hàng (CUSTOMER) mới được phép đăng nhập.');
      }
      if (user.isActive != true) {
        throw Exception('Tài khoản chưa được kích hoạt hoặc đã bị khóa.');
      }

      // 🧠 Lưu thông tin vào SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // dọn sạch dữ liệu cũ
      await prefs.setString('token', token);
      await prefs.setString('userId', user.id);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('userName', user.name ?? '');
      await prefs.setString('userRole', user.role);
      await prefs.setBool('userActive', user.isActive);

      return AuthResult(user, token);
    } else {
      throw Exception('Đăng nhập thất bại (${res.statusCode}).');
    }
  }

  /// 🧹 Đăng xuất
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('userEmail');
    await prefs.remove('userName');
    await prefs.remove('userRole');
    await prefs.remove('userActive');
  }

  /// 🧾 Lấy thông tin user đã lưu
  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId');
    if (id == null) return null;
    return User(
      id: id,
      email: prefs.getString('userEmail') ?? '',
      name: prefs.getString('userName'),
      role: prefs.getString('userRole') ?? 'CUSTOMER',
      isActive: prefs.getBool('userActive') ?? true,
      createdAt: '', // backend không trả, chỉ để placeholder
    );
  }

  /// 🔍 Kiểm tra đã đăng nhập chưa
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  /// 🔑 Lấy token hiện tại
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
