import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';
import '../models/product.dart';
import '../models/product_variant.dart' as pv;
import '../services/cart_service.dart';
import '../widgets/review_section.dart';

/// 🔹 Tiện ích Auth đọc token + role
class AuthHelper {
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  static Future<String?> role() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }
}

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? product;
  List<pv.ProductVariant> variants = [];
  String? selectedVariantId;
  int currentImage = 0;
  bool loading = true;
  bool adding = false;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  /// 🧩 Lấy chi tiết sản phẩm + biến thể
  Future<void> _fetchDetail() async {
    setState(() => loading = true);
    try {
      final pRes =
          await http.get(Uri.parse('${ApiConfig.baseUrl}/product/${widget.productId}'));
      final vRes = await http.get(
          Uri.parse('${ApiConfig.baseUrl}/product-variant?productId=${widget.productId}'));

      if (pRes.statusCode == 200) {
        final pJson = jsonDecode(pRes.body);
        product = Product.fromJson(Map<String, dynamic>.from(pJson));
      }

      if (vRes.statusCode == 200) {
        final body = vRes.body;
        if (body.isNotEmpty) {
          final decoded = jsonDecode(body);
          List<dynamic> rawList = [];
          if (decoded is Map && decoded['items'] is List) {
            rawList = decoded['items'];
          } else if (decoded is List) {
            rawList = decoded;
          }
          variants = rawList
              .map((e) => pv.ProductVariant.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải chi tiết sản phẩm: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  /// 🛒 Thêm sản phẩm vào giỏ
  Future<void> _addToCart() async {
    if (!await AuthHelper.isLoggedIn()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để thêm sản phẩm vào giỏ.')),
      );
      return;
    }

    final role = (await AuthHelper.role())?.toUpperCase();
    debugPrint('🔐 Vai trò hiện tại: $role');
    if (role != 'CUSTOMER') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Chỉ tài khoản khách hàng mới được thêm giỏ.')),
      );
      return;
    }

    if (variants.isNotEmpty && selectedVariantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn phiên bản sản phẩm trước.')),
      );
      return;
    }

    setState(() => adding = true);
    try {
      await CartService.addItem(
        variantId: selectedVariantId ?? variants.first.id,
        quantity: 1,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🛒 Thêm vào giỏ hàng thành công!')),
      );
    } catch (e) {
      debugPrint('❌ Lỗi thêm giỏ hàng: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Không thể thêm sản phẩm vào giỏ.')),
      );
    } finally {
      setState(() => adding = false);
    }
  }

  String _fmt(double n) =>
      n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    if (product == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy sản phẩm.')),
      );
    }

    final p = product!;
    final images = p.images.isNotEmpty
        ? p.images.map((e) => e.url).toList()
        : ['https://via.placeholder.com/800x1000?text=No+Image'];

    final base = p.price;
    final finalP = p.finalPrice > 0 ? p.finalPrice : p.price;
    final compareAt = p.compareAt ?? 0;
    final hasPromo = finalP < base;
    final showCompare = !hasPromo && compareAt > base;
    final percent = hasPromo
        ? (((base - finalP) / base) * 100).round()
        : (showCompare ? (((compareAt - base) / compareAt) * 100).round() : 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🖼️ Hình ảnh
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(images[currentImage], fit: BoxFit.cover),
                  ),
                  if (images.length > 1)
                    ...[
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new),
                          onPressed: () => setState(() {
                            currentImage =
                                (currentImage == 0) ? images.length - 1 : currentImage - 1;
                          }),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          onPressed: () => setState(() {
                            currentImage =
                                (currentImage == images.length - 1) ? 0 : currentImage + 1;
                          }),
                        ),
                      ),
                    ],
                  if (percent > 0)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-$percent%',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 💰 Giá
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hasPromo || showCompare)
                  Text(
                    '${_fmt(base)}đ ',
                    style: const TextStyle(
                      color: Colors.grey,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(
                  '${_fmt(finalP)}đ',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: hasPromo ? Colors.red : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (p.shortDesc != null && p.shortDesc!.isNotEmpty)
              Text(p.shortDesc!, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 14),

            // 🔸 Biến thể (gộp 1 dòng)
            if (variants.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chọn phiên bản:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: variants.map((v) {
                      final opt = v.optionJson ?? {};
                      final parts = <String>[];
                      if (opt['color'] != null) parts.add('Màu: ${opt['color']}');
                      if (opt['size'] != null) parts.add('Size: ${opt['size']}');
                      final label = parts.isNotEmpty ? parts.join(' • ') : v.sku;
                      final disabled = (v.inventory?.stockOnHand ?? 0) <= 0;
                      final selected = selectedVariantId == v.id;

                      return ChoiceChip(
                        label: Text(
                          label,
                          style: TextStyle(
                            color: disabled
                                ? Colors.grey
                                : (selected ? Colors.white : Colors.black),
                          ),
                        ),
                        selected: selected,
                        onSelected: disabled
                            ? null
                            : (s) => setState(() => selectedVariantId = s ? v.id : null),
                        selectedColor: Colors.black,
                        backgroundColor: Colors.grey.shade200,
                      );
                    }).toList(),
                  ),
                ],
              ),

            const SizedBox(height: 25),

            // 🛒 Nút thêm giỏ
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: adding
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.add_shopping_cart),
                label: Text(adding ? 'Đang thêm...' : 'Thêm vào giỏ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: adding ? null : _addToCart,
              ),
            ),

            const SizedBox(height: 30),
            ReviewSection(productId: p.id),
          ],
        ),
      ),
    );
  }
}
