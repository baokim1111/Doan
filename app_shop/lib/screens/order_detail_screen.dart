import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic>? initialOrder;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool loading = true;
  Map<String, dynamic>? order;

  @override
  void initState() {
    super.initState();
    order = widget.initialOrder;
    _load();
  }

  // 🟡 Header có token
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _u(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  // 🟢 Load dữ liệu đơn hàng
  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final res = await http.get(_u('/order/${widget.orderId}'), headers: await _headers());
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          order = (data is Map && data['order'] is Map) ? data['order'] : data;
        });
      } else {
        debugPrint('⚠️ Lỗi tải đơn hàng: ${res.body}');
      }
    } catch (e) {
      debugPrint('❌ Lỗi kết nối API: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  String _fmt(num n) =>
      n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

  @override
  Widget build(BuildContext context) {
    final o = order;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đơn hàng'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: loading && o == null
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : o == null
              ? const Center(child: Text('Không tìm thấy đơn hàng.'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(14),
                    children: [
                      _section(
                        title: '📦 Thông tin đơn hàng',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _kv('Mã đơn', o['code'] ?? ''),
                            _kv('Ngày tạo', _dateStr(o['createdAt'])),
                            _kv('Thanh toán', (o['paymentStatus'] ?? 'PENDING').toString()),
                            _kv('Giao hàng', (o['fulfillmentStatus'] ?? 'DRAFT').toString()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _section(
                        title: '🚚 Địa chỉ giao hàng',
                        child: _addressBlock(o['address']),
                      ),
                      const SizedBox(height: 12),
                      _section(
                        title: '🛍️ Sản phẩm',
                        child: Column(
                          children: (o['items'] as List? ?? [])
                              .map((it) => _orderItemTile(it))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _section(
                        title: '💰 Tổng kết đơn hàng',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _kv('Tạm tính', '${_fmt((o['subtotal'] ?? 0))}₫'),
                            _kv('Giảm giá', '-${_fmt((o['discountTotal'] ?? 0))}₫'),
                            _kv('Phí vận chuyển', '${_fmt((o['shippingFee'] ?? 0))}₫'),
                            _kv('Thuế', '${_fmt((o['taxTotal'] ?? 0))}₫'),
                            const Divider(),
                            _kvBold('Thành tiền', '${_fmt((o['grandTotal'] ?? 0))}₫'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: const Text('Tiếp tục mua sắm'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.amber,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  // ==== COMPONENTS ====

  Widget _section({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(k, style: const TextStyle(color: Colors.black87))),
          Text(v, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _kvBold(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
              child: Text(k, style: const TextStyle(fontWeight: FontWeight.bold))),
          Text(
            v,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.redAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressBlock(dynamic a) {
    if (a == null) return const Text('—');
    final line =
        '${a['street'] ?? ''}, ${a['ward'] ?? ''}, ${a['district'] ?? ''}, ${a['province'] ?? ''}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${a['recipient']} — ${a['phone']}',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(line, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _orderItemTile(dynamic it) {
    final name = it['name'] ?? 'Sản phẩm';
    final qty = (it['qty'] ?? it['quantity'] ?? 1) as int;
    final price = (it['price'] ?? 0) as int;
    final total = (it['total'] ?? (qty * price)) as int;

    // ✅ Lấy thông tin biến thể (màu/size)
    String label = '';
    final variant = it['variant'] ?? {};
    final opt = (variant is Map) ? variant['optionJson'] : null;
    if (opt is Map) {
      final parts = <String>[];
      if (opt['color'] != null && '${opt['color']}'.isNotEmpty) {
        parts.add('Màu: ${opt['color']}');
      }
      if (opt['size'] != null && '${opt['size']}'.isNotEmpty) {
        parts.add('Size: ${opt['size']}');
      }
      label = parts.join(' • ');
    }

    // ✅ Lấy ảnh
    final image = (it['image'] ??
        it['product']?['images']?.firstWhere(
          (x) => (x['isPrimary'] == true),
          orElse: () => (it['product']?['images']?.isNotEmpty == true
              ? it['product']['images'][0]
              : null),
        )?['url']) ??
        '';

    final imageUrl = image.isNotEmpty && image.startsWith('http')
        ? image
        : 'https://dummyimage.com/200x200/cccccc/000000&text=LATN';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: SizedBox(
          width: 56,
          height: 56,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: Colors.grey.shade200, child: const Icon(Icons.image)),
            ),
          ),
        ),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label.isNotEmpty)
              Text(label, style: const TextStyle(color: Colors.black54)),
            Text('$qty × ${_fmt(price)}₫'),
          ],
        ),
        trailing: Text('${_fmt(total)}₫',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  String _dateStr(dynamic iso) {
    if (iso == null) return '—';
    try {
      final d = DateTime.tryParse(iso.toString());
      if (d == null) return '—';
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '—';
    }
  }
}
