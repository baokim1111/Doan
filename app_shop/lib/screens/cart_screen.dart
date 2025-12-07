import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CartItem> items = [];
  bool loading = true;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  /// 🔹 Tải giỏ hàng
  Future<void> _loadCart() async {
    setState(() => loading = true);
    try {
      final data = await CartService.getCartItems();
      setState(() => items = data);
    } catch (e) {
      debugPrint('❌ Lỗi load giỏ hàng: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  /// 🔹 Tổng tiền
  double get total => items.fold(0, (sum, i) => sum + i.priceSnap * i.quantity);

  /// 🔹 Định dạng tiền
  String _fmt(num n) =>
      n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

  /// 🔹 Xóa 1 item
  Future<void> _removeItem(String id) async {
    try {
      await CartService.removeItem(id);
      _loadCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Không xoá được sản phẩm: $e')),
      );
    }
  }

  /// 🔹 Cập nhật số lượng
  Future<void> _updateQuantity(CartItem item, int newQty) async {
    if (newQty <= 0) {
      await _removeItem(item.id);
      return;
    }
    setState(() => updating = true);
    try {
      await CartService.updateQuantity(item.id, newQty);
      await _loadCart();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Lỗi cập nhật số lượng')),
      );
    } finally {
      setState(() => updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🛒 Giỏ hàng của bạn'),
        backgroundColor: Colors.orange.shade600,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : RefreshIndicator(
              onRefresh: _loadCart,
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'Giỏ hàng trống.',
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final variant = item.variant;
                              final product = variant.product ?? item.product;

                              final color = variant.color;
                              final size = variant.size;

                              final basePrice =
                                  product.compareAt ?? item.priceSnap;
                              final price = item.priceSnap;
                              final discount = basePrice > price && basePrice > 0;
                              final isGift = price == 0;
                              // ignore: unused_local_variable
                              final promo = product.appliedPromotion;

                              return Card(
                                color:
                                    isGift ? Colors.amber.shade50 : Colors.white,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 3,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          product.primaryImage,
                                          width: 70,
                                          height: 70,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            color: Colors.grey.shade200,
                                            width: 70,
                                            height: 70,
                                            child: const Icon(
                                              Icons.image_not_supported,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (color.isNotEmpty || size.isNotEmpty)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(top: 2),
                                                child: Text(
                                                  [
                                                    if (color.isNotEmpty)
                                                      "Màu: $color",
                                                    if (size.isNotEmpty)
                                                      "Size: $size"
                                                  ].join(" – "),
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(height: 4),

                                            // 🔹 Giá
                                            Row(
                                              children: [
                                                if (discount)
                                                  Text(
                                                    '${_fmt(basePrice)}₫ ',
                                                    style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 13,
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                    ),
                                                  ),
                                                Text(
                                                  '${_fmt(price)}₫',
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                    color: isGift
                                                        ? Colors.green.shade700
                                                        : Colors.redAccent,
                                                  ),
                                                ),
                                                if (discount)
                                                  Container(
                                                    margin: const EdgeInsets.only(
                                                        left: 6),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.redAccent,
                                                      borderRadius:
                                                          BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '-${((1 - price / basePrice) * 100).round()}%',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),

                                            // 🔸 Tăng/giảm số lượng
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color:
                                                            Colors.grey.shade300),
                                                    borderRadius:
                                                        BorderRadius.circular(8),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      IconButton(
                                                        icon: const Icon(Icons.remove,
                                                            size: 20),
                                                        onPressed: updating
                                                            ? null
                                                            : () => _updateQuantity(
                                                                item,
                                                                item.quantity - 1),
                                                      ),
                                                      Text('${item.quantity}',
                                                          style:
                                                              const TextStyle(fontSize: 16)),
                                                      IconButton(
                                                        icon: const Icon(Icons.add,
                                                            size: 20),
                                                        onPressed: updating
                                                            ? null
                                                            : () => _updateQuantity(
                                                                item,
                                                                item.quantity + 1),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: const Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.redAccent,
                                                  ),
                                                  onPressed: () =>
                                                      _removeItem(item.id),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // 🔹 Tổng cộng + Nút thanh toán
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          color: Colors.orange.shade50,
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Tổng cộng:',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${_fmt(total)}₫',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: items.isEmpty
                                    ? null
                                    : () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  const CheckoutScreen()),
                                        ),
                                icon: const Icon(Icons.payment),
                                label: const Text('Tiến hành thanh toán'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.amber,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 14, horizontal: 20),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }
}
