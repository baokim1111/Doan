import 'package:flutter/material.dart';
import '../services/wishlist_service.dart';
import '../services/cart_service.dart';
import '../models/product.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  List<Product> list = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    setState(() => loading = true);
    try {
      final data = await WishlistService.getWishlist();
      setState(() => list = data);
    } catch (e) {
      debugPrint('❌ Lỗi tải wishlist: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _remove(String id) async {
    try {
      await WishlistService.remove(id);
      _loadWishlist();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Không xoá được: $e')),
      );
    }
  }

  Future<void> _addToCart(Product p) async {
    try {
      final variantId =
          p.variants.isNotEmpty ? p.variants.first.id : '';
      await CartService.addItem(variantId: variantId, quantity: 1);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🛒 Đã thêm vào giỏ hàng!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Lỗi thêm vào giỏ hàng: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('❤️ Danh sách yêu thích'),
        backgroundColor: Colors.pink.shade600,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWishlist,
              child: list.isEmpty
                  ? const Center(
                      child: Text('Chưa có sản phẩm yêu thích.',
                          style: TextStyle(fontSize: 16)),
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final p = list[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          child: ListTile(
                            leading: Image.network(
                              p.primaryImage,
                              width: 60,
                              fit: BoxFit.cover,
                            ),
                            title: Text(p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                                '${p.brandName ?? ''}  |  ${_fmt(p.price)}₫'),
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.add_shopping_cart,
                                      color: Colors.orange),
                                  onPressed: () => _addToCart(p),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.redAccent),
                                  onPressed: () => _remove(p.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  String _fmt(double n) => n
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');
}
