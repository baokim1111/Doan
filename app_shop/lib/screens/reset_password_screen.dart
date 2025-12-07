import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final passCtrl = TextEditingController();
  final pass2Ctrl = TextEditingController();
  bool loading = false;

  Future<void> _reset() async {
    final p1 = passCtrl.text.trim();
    final p2 = pass2Ctrl.text.trim();

    if (p1.isEmpty || p2.isEmpty) {
      _toast("Vui lòng nhập đầy đủ");
      return;
    }
    if (p1 != p2) {
      _toast("Mật khẩu không khớp");
      return;
    }

    setState(() => loading = true);
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': widget.email,
          'password': p1,
        }),
      );

      if (res.statusCode == 200) {
        _toast("🔒 Đổi mật khẩu thành công");
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      } else {
        final msg = jsonDecode(res.body)['message'] ?? 'Lỗi';
        _toast("❌ $msg");
      }
    } catch (e) {
      _toast("Lỗi kết nối");
    } finally {
      setState(() => loading = false);
    }
  }

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Đặt lại mật khẩu', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.amber),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _field(passCtrl, 'Mật khẩu mới', Icons.lock),
            const SizedBox(height: 12),
            _field(pass2Ctrl, 'Nhập lại mật khẩu', Icons.lock),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading ? null : _reset,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.amber,
                  minimumSize: const Size(double.infinity, 50)),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Đặt lại mật khẩu"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon) {
    return TextField(
      controller: c,
      obscureText: true,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
