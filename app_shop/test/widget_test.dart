import 'package:flutter_test/flutter_test.dart';
import 'package:app_shop/main.dart'; // ✅ đúng tên package của bạn

void main() {
  testWidgets('LATNApp hiển thị màn hình đăng nhập khi chưa đăng nhập', (tester) async {
    // 🧩 Khởi động ứng dụng với trạng thái chưa đăng nhập
    await tester.pumpWidget(const LATNApp());

    // 🕵️‍♂️ Kiểm tra xem có nút "ĐĂNG NHẬP" hay không
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
  });

  testWidgets('LATNApp có thể hiển thị MainScreen khi đã đăng nhập', (tester) async {
    // 🧠 Giả lập dữ liệu user (fake login)
    const fakeUserJson = '{"name":"Trần Hữu Ái Anh","email":"gtran9456@gmail.com"}';

    // 🔥 Gọi app với trạng thái đã đăng nhập
    await tester.pumpWidget(const LATNApp(
      isLoggedIn: true,
      userJson: fakeUserJson,
    ));

    // 🕵️‍♂️ Kiểm tra header hiển thị tên người dùng
    expect(find.textContaining('Xin chào'), findsOneWidget);
  });
}
