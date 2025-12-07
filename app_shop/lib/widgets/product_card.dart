import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../services/wishlist_service.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool inWishlist = false;
  bool addingCart = false;

  @override
  void initState() {
    super.initState();
    _checkWishlist();
  }

  Future<void> _checkWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    try {
      final list = await WishlistService.getWishlist();
      setState(() {
        inWishlist = list.any((e) => e.id == widget.product.id);
      });
    } catch (e) {
      debugPrint('❌ Wishlist check error: $e');
    }
  }

  Future<void> _toggleWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Vui lòng đăng nhập để thêm yêu thích')),
      );
      return;
    }

    try {
      if (inWishlist) {
        await WishlistService.remove(widget.product.id);
        setState(() => inWishlist = false);
      } else {
        await WishlistService.add(widget.product.id);
        setState(() => inWishlist = true);
      }
    } catch (e) {
      debugPrint('❌ Wishlist toggle error: $e');
    }
  }

  Future<void> _addToCart() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Vui lòng đăng nhập để thêm vào giỏ hàng')),
      );
      return;
    }

    setState(() => addingCart = true);
    try {
      final variantId = widget.product.variants.isNotEmpty
          ? widget.product.variants.first.id
          : '';

      final ok = await CartService.addItem(
        variantId: variantId,
        quantity: 1,
      );

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🛒 Đã thêm vào giỏ hàng!')),
        );
      }
    } catch (e) {
      debugPrint('❌ Cart add error: $e');
    } finally {
      setState(() => addingCart = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    // ===== 🧮 Tính giá và giảm giá =====
    final double basePrice = (p.price).toDouble();
    final double finalPrice = (p.finalPrice).toDouble();
    final double compareAt = (p.compareAt ?? 0).toDouble();

    final bool hasPromo = finalPrice > 0 && finalPrice < basePrice;
    final bool hasCompare = !hasPromo && compareAt > basePrice;

    int discountPercent = 0;
    if (hasPromo) {
      discountPercent = ((basePrice - finalPrice) / basePrice * 100).round();
    } else if (hasCompare) {
      discountPercent = ((compareAt - basePrice) / compareAt * 100).round();
    }

    final double displayPrice = hasPromo ? finalPrice : basePrice;

    // ===== 🧾 Giao diện =====
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/product/${p.id}'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== ẢNH + BADGE =====
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 3 / 4,
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                    child: Image.network(
                      p.primaryImage,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 60,
                      ),
                    ),
                  ),
                ),
                // 🔴 Badge giảm giá
                if (discountPercent > 0)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.shade700,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: Text(
                        '-$discountPercent%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),

                // ❤️ Wishlist
                Positioned(
                  top: 6,
                  right: 6,
                  child: IconButton(
                    icon: Icon(
                      inWishlist ? Icons.favorite : Icons.favorite_border,
                      color: inWishlist ? Colors.redAccent : Colors.black54,
                    ),
                    onPressed: _toggleWishlist,
                  ),
                ),

                // 🔵 Label khuyến mãi (tên promotion)
                if (p.appliedPromotion != null)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        p.appliedPromotion!.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),

            // ===== TÊN & GIÁ =====
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (hasPromo || hasCompare)
                        Text(
                          _formatCurrency(hasPromo ? basePrice : compareAt),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      const SizedBox(width: 4),
                      Text(
                        _formatCurrency(displayPrice),
                        style: TextStyle(
                          color: (hasPromo || hasCompare)
                              ? Colors.redAccent
                              : Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ===== NÚT THÊM VÀO GIỎ =====
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: addingCart ? null : _addToCart,
                      icon: addingCart
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.orange,
                              ),
                            )
                          : const Icon(Icons.shopping_cart_outlined, size: 18),
                      label: const Text('Thêm vào giỏ'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange.shade800,
                        side: BorderSide(color: Colors.orange.shade600),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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

  // ===== 🔢 Format tiền kiểu VN =====
  String _formatCurrency(double n) {
    return '${n.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}₫';
  }
}
