import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailCtrl = TextEditingController();
  bool sending = false;

  // ==============================
  // 🟡 Toast helper
  // ==============================
  void _toast(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );
  }

  // ==============================
  // 🔥 Hàm gửi yêu cầu quên mật khẩu
  // ==============================
  Future<void> _send() async {
    final email = emailCtrl.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      _toast('Vui lòng nhập email hợp lệ.');
      return;
    }

    setState(() => sending = true);

    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      // Chấp nhận mọi mã 2xx (200 – 299)
      if (res.statusCode >= 200 && res.statusCode < 300) {
        _toast(
          'Nếu email tồn tại, hệ thống đã gửi hướng dẫn khôi phục.',
          success: true,
        );
      } else {
        _toast('Không thể gửi yêu cầu lúc này.');
      }
    } catch (e) {
      _toast('Lỗi kết nối. Vui lòng thử lại sau.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  // ==============================
  // 🏗️ UI
  // ==============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quên mật khẩu'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              'Nhập email để nhận liên kết đặt lại mật khẩu.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 25),

            // Email Box
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                label: const Text('Email'),
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: sending ? null : _send,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: sending
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Gửi yêu cầu',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'Nếu email tồn tại, hệ thống đã gửi hướng dẫn khôi phục.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
