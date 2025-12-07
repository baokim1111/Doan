import 'package:flutter/material.dart';

class ConfirmRegisterScreen extends StatelessWidget {
  final String email;
  const ConfirmRegisterScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xác nhận email', style: TextStyle(color: Colors.amber)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.amber),
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🎉 Đăng ký thành công!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              "Chúng tôi đã gửi email xác nhận tới:",
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            const SizedBox(height: 6),
            Text(
              email,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            const Text(
              "Hãy mở email và nhấn vào liên kết xác nhận để kích hoạt tài khoản.",
              style: TextStyle(fontSize: 15),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.amber,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Đã xác nhận – Đăng nhập"),
            ),
          ],
        ),
      ),
    );
  }
}
