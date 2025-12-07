import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;

  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool loading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint("▶️ START: $url");
            setState(() => loading = true);
          },

          onPageFinished: (url) {
            debugPrint("✅ FINISH: $url");
            setState(() => loading = false);
          },

          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;
            debugPrint("🌐 NAVIGATE: $url");

            // Nếu chứa tham số từ VNPay => ĐÓ LÀ RETURN URL
            if (_isVnpReturnUrl(url)) {
              try {
                final uri = Uri.parse(url);
                final code = uri.queryParameters["vnp_ResponseCode"];
                final success = code == "00";

                debugPrint("🎉 VNPay success = $success");

                // Đóng WebView, trả kết quả cho màn hình trước
                Navigator.pop(context, success);

                // Chặn load URL (ngăn lỗi localhost)
                return NavigationDecision.prevent;

              } catch (e) {
                debugPrint("❌ Parse error: $e");
              }
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  bool _isVnpReturnUrl(String url) {
    return url.contains("vnp_ResponseCode");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán VNPAY'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (loading)
            const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}
