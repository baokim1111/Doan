import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_config.dart';
import '../models/cart.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';
import 'order_detail_screen.dart';
import 'payment_webview_screen.dart';

enum PaymentMethod { COD, ONLINE }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool loading = true;
  bool applying = false;
  bool placing = false;

  Cart? cart;
  List<dynamic> addresses = [];
  String? selectedAddressId;

  PaymentMethod method = PaymentMethod.COD;

  final TextEditingController couponCtrl = TextEditingController();
  Map<String, dynamic>? coupon;
  String? couponError;

  int shippingFee = 0;
  String note = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _u(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<void> _loadAll() async {
    setState(() => loading = true);
    try {
      cart = await CartService.getCart();

      final res = await http.get(_u('/address'), headers: await _headers());
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        addresses = list;

        final def = addresses.firstWhere(
          (a) => a['isDefault'] == true,
          orElse: () => (addresses.isNotEmpty ? addresses.first : null),
        );

        if (def != null) selectedAddressId = def['id'];
      }
    } catch (e) {
      debugPrint('❌ Lỗi load checkout: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  // ==== TÍNH TIỀN =======================================================
  int get subtotal {
    if (cart == null) return 0;
    final s = cart!.items.fold<double>(0, (sum, it) => sum + it.total);
    return s.round();
  }

  int get couponDiscount {
    if (coupon == null) return 0;

    final type = (coupon!['type'] ?? '').toString().toUpperCase();
    final value = (coupon!['value'] is num)
        ? (coupon!['value'] as num).toDouble()
        : double.tryParse('${coupon!['value']}') ?? 0;

    if (type == 'PERCENT') {
      return ((subtotal * value) / 100).round();
    }
    return value.round();
  }

  int get grandTotal {
    final g = subtotal - couponDiscount + shippingFee;
    return g.clamp(0, 1 << 31);
  }

  String _fmt(num n) =>
      n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

  // ==== ÁP MÃ ============================================================
  Future<void> _applyCoupon() async {
    final code = couponCtrl.text.trim();
    if (code.isEmpty) {
      setState(() {
        coupon = null;
        couponError = 'Vui lòng nhập mã.';
      });
      return;
    }

    setState(() {
      applying = true;
      couponError = null;
    });

    try {
      final res = await http.get(_u('/coupon/$code'), headers: await _headers());
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final c = (data is Map && data['coupon'] is Map) ? data['coupon'] : data;

        if (c is Map) {
          setState(() => coupon = Map<String, dynamic>.from(c));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Áp mã thành công!')),
          );
        } else {
          setState(() => couponError = 'Mã không hợp lệ.');
        }
      } else {
        setState(() => couponError = 'Mã không hợp lệ hoặc hết hạn.');
      }
    } catch (e) {
      setState(() => couponError = 'Không thể áp mã lúc này.');
    } finally {
      setState(() => applying = false);
    }
  }

  // ==== TẠO ĐƠN ===========================================================
  Future<void> _placeOrder() async {
    if (cart == null || cart!.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Giỏ hàng đang trống.')),
      );
      return;
    }
    if (selectedAddressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn địa chỉ.')),
      );
      return;
    }

    setState(() => placing = true);

    try {
      final payload = {
        'addressId': selectedAddressId,
        'paymentMethod': method == PaymentMethod.COD ? 'COD' : 'ONLINE',
        if (coupon != null) 'couponCode': coupon!['code'],
        'note': note,
        'items': cart!.items
            .map((i) => {
                  'variantId': i.variant.id,
                  'quantity': i.quantity,
                })
            .toList(),
        'shippingFee': shippingFee,
      };

      http.Response res =
          await http.post(_u('/order'), headers: await _headers(), body: jsonEncode(payload));

      if (res.statusCode == 404) {
        res = await http.post(_u('/order/checkout'),
            headers: await _headers(), body: jsonEncode(payload));
      }

      if (res.statusCode != 200 && res.statusCode != 201) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('❌ Lỗi tạo đơn: ${res.body}')));
        return;
      }

      final data = jsonDecode(res.body);
      final ord = (data is Map && data['order'] is Map) ? data['order'] : data;

      bool paid = false;

      // === THANH TOÁN ONLINE ================
     if (method == PaymentMethod.ONLINE) {
  try {
    final payRes = await http.post(
      _u('/payment/public/vnpay/create'),
      headers: await _headers(),
      body: jsonEncode({
        'orderId': ord['id'],
        'amount': grandTotal,
      }),
    );

    if (payRes.statusCode == 200 || payRes.statusCode == 201) {
      final payData = jsonDecode(payRes.body);
      final paymentUrl = payData['paymentUrl'] ?? payData['url'];

      debugPrint("🔗 Payment URL: $paymentUrl");

      if (paymentUrl != null) {
        final result = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentWebViewScreen(
              paymentUrl: paymentUrl,
            ),
          ),
        );

        paid = result == true;

        if (paid) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('💳 Thanh toán thành công!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thanh toán chưa hoàn tất.')),
          );
        }
      }
    }
  } catch (e) {
    debugPrint('❌ Lỗi thanh toán: $e');
  }
}


      await CartService.clearCart();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(
            orderId: ord['id'],
            initialOrder: ord,
          ),
        ),
      );
    } catch (e) {
      debugPrint('❌ Lỗi tạo đơn: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể tạo đơn.')),
      );
    } finally {
      setState(() => placing = false);
    }
  }

  // ==== UI =================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : (cart == null || cart!.items.isEmpty)
              ? const Center(child: Text('Giỏ hàng trống.'))
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          _section(
                            title: 'Địa chỉ giao hàng',
                            child: addresses.isEmpty
                                ? const Text('Bạn chưa có địa chỉ.')
                                : Column(
                                    children: addresses.map((a) {
                                      final id = a['id'];
                                      final line =
                                          '${a['street']}, ${a['ward']}, ${a['district']}, ${a['province']}';

                                      return RadioListTile<String>(
                                        value: id,
                                        groupValue: selectedAddressId,
                                        onChanged: (v) => setState(() => selectedAddressId = v),
                                        title: Text('${a['recipient']} — ${a['phone']}'),
                                        subtitle: Text(line),
                                        secondary: a['isDefault'] == true
                                            ? const Chip(
                                                label: Text('Mặc định'),
                                                backgroundColor: Color(0xFFE8F5E9),
                                              )
                                            : null,
                                      );
                                    }).toList(),
                                  ),
                          ),
                          const SizedBox(height: 10),

                          _section(
                            title: 'Sản phẩm',
                            child: Column(
                              children: cart!.items.map((i) => _cartRow(i)).toList(),
                            ),
                          ),

                          const SizedBox(height: 10),
                          _section(
                            title: 'Mã giảm giá',
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: couponCtrl,
                                    decoration: const InputDecoration(
                                      hintText: 'Nhập mã khuyến mãi',
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: applying ? null : _applyCoupon,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.amber,
                                  ),
                                  child: applying
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Text('Áp dụng'),
                                ),
                              ],
                            ),
                          ),

                          if (couponError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(couponError!,
                                  style: const TextStyle(color: Colors.redAccent)),
                            ),

                          if (coupon != null)
                            Row(
                              children: [
                                Chip(
                                  label: Text('Đã áp: ${coupon!['code']}'),
                                  backgroundColor: const Color(0xFFFFF3E0),
                                ),
                                IconButton(
                                  onPressed: () => setState(() => coupon = null),
                                  icon: const Icon(Icons.close),
                                )
                              ],
                            ),

                          const SizedBox(height: 10),

                          _section(
                            title: 'Phương thức thanh toán',
                            child: Column(
                              children: [
                                RadioListTile<PaymentMethod>(
                                  title: const Text('Thanh toán khi nhận hàng (COD)'),
                                  value: PaymentMethod.COD,
                                  groupValue: method,
                                  onChanged: (v) => setState(() => method = v!),
                                ),
                                RadioListTile<PaymentMethod>(
                                  title: const Text('Thanh toán Online (VNPAY)'),
                                  value: PaymentMethod.ONLINE,
                                  groupValue: method,
                                  onChanged: (v) => setState(() => method = v!),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          _section(
                            title: 'Ghi chú',
                            child: TextField(
                              maxLines: 2,
                              onChanged: (v) => note = v,
                              decoration: const InputDecoration(
                                hintText: 'Ghi chú cho shop / shipper…',
                                isDense: true,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          _section(
                            title: 'Tổng kết đơn hàng',
                            child: Column(
                              children: [
                                _rowKV('Tạm tính', '${_fmt(subtotal)}₫'),
                                _rowKV('Giảm giá', '-${_fmt(couponDiscount)}₫'),
                                _rowKV('Phí vận chuyển', '${_fmt(shippingFee)}₫'),
                                const Divider(),
                                _rowKV('Thành tiền', '${_fmt(grandTotal)}₫',
                                    big: true, highlight: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // BOTTOM BAR
                    SafeArea(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                              offset: Offset(0, -3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Tổng: ${_fmt(grandTotal)}₫',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: placing
    ? null
    : () {
        debugPrint("🟢 NÚT ĐẶT HÀNG ĐƯỢC BẤM!");
        _placeOrder();
      },

                              icon: placing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_outline),
                              label: Text(placing ? 'Đang xử lý…' : 'Đặt hàng'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.amber,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _rowKV(String k, String v, {bool big = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(k)),
          Text(
            v,
            style: TextStyle(
              fontSize: big ? 18 : 14,
              fontWeight: big ? FontWeight.w800 : FontWeight.w600,
              color: highlight ? Colors.redAccent : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartRow(CartItem i) {
    final opts = i.variant.optionJson ?? {};
    final label = [
      if (opts['color'] != null) 'Màu: ${opts['color']}',
      if (opts['size'] != null) 'Size: ${opts['size']}',
    ].where((e) => e.isNotEmpty).join(' • ');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          i.productImage,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(i.productName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) Text(label),
          Text('${i.quantity} × ${_fmt(i.priceSnap)}₫'),
        ],
      ),
      trailing: Text(
        '${_fmt(i.total)}₫',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
