import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import 'confirm_register_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final pass2Ctrl = TextEditingController();

  bool loading = false;

  Future<void> _register() async {
    final name = nameCtrl.text.trim();
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final pass2 = pass2Ctrl.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      _toast('Vui lòng điền đầy đủ thông tin');
      return;
    }
    if (pass != pass2) {
      _toast('Mật khẩu không khớp');
      return;
    }

    setState(() => loading = true);
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': pass,
        }),
      );

      if (res.statusCode == 201 || res.statusCode == 200) {
        _toast('🎉 Đăng ký thành công! Vui lòng kiểm tra email');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ConfirmRegisterScreen(email: email),
          ),
        );
      } else {
        final msg = jsonDecode(res.body)['message'] ?? 'Đăng ký thất bại';
        _toast('❌ $msg');
      }
    } catch (e) {
      _toast('Lỗi kết nối: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo tài khoản', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.amber),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            _input(nameCtrl, 'Họ và tên', Icons.person),
            const SizedBox(height: 12),
            _input(emailCtrl, 'Email', Icons.email),
            const SizedBox(height: 12),
            _input(passCtrl, 'Mật khẩu', Icons.lock, isPass: true),
            const SizedBox(height: 12),
            _input(pass2Ctrl, 'Nhập lại mật khẩu', Icons.lock, isPass: true),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading ? null : _register,
              style: _btn(),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Đăng ký"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String hint, IconData icon,
      {bool isPass = false}) {
    return TextField(
      controller: c,
      obscureText: isPass,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  ButtonStyle _btn() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.black,
      foregroundColor: Colors.amber,
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
