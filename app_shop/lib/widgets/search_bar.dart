import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import '../screens/product_detail_screen.dart';
import '../screens/products_screen.dart';

class SearchBar extends StatefulWidget {
  const SearchBar({super.key});

  @override
  State<SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<SearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  List<dynamic> _suggestions = [];
  bool _showSuggestions = false;
  Timer? _debounce;

  /// 🧠 Hàm xử lý ảnh an toàn
  String _getSafeImage(dynamic images) {
    if (images == null) return 'https://via.placeholder.com/80';
    if (images is String && images.startsWith('http')) return images;
    if (images is Map && images['url'] != null) return images['url'];
    if (images is List && images.isNotEmpty) {
      final first = images.first;
      if (first is Map && first['url'] != null) return first['url'];
      if (first is String && first.startsWith('http')) return first;
    }
    return 'https://via.placeholder.com/80';
  }

  /// 🧠 Debounce input để tránh spam API
  void _onChanged(String q) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _fetchSuggestions(q);
    });
  }

  /// 📡 Lấy gợi ý sản phẩm từ API
  Future<void> _fetchSuggestions(String q) async {
    final keyword = q.trim();
    if (keyword.isEmpty) {
      if (!mounted) return;
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/product?name=$keyword'),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        List items = [];
        if (data is List) {
          items = data;
        } else if (data is Map && data.containsKey('items')) {
          items = data['items'] ?? [];
        }

        if (!mounted) return;
        setState(() {
          _suggestions = items.take(6).toList();
          _showSuggestions = _suggestions.isNotEmpty;
        });
      } else {
        debugPrint('❌ Search API error: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Search suggestion error: $e');
    }
  }

  /// 🔍 Khi nhấn Enter → mở trang danh sách sản phẩm
  void _handleSubmit(String keyword) {
    // ✅ Fix: nếu keyword rỗng thì fallback controller.text
    final k = keyword.trim().isNotEmpty
        ? keyword.trim()
        : _controller.text.trim();
    if (k.isEmpty) return;

    FocusScope.of(context).unfocus();
    setState(() => _showSuggestions = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductsScreen(keyword: k)),
    );
  }

  /// 🖱️ Khi chọn 1 sản phẩm trong danh sách gợi ý
  void _handleSelect(dynamic p) {
    FocusScope.of(context).unfocus();
    setState(() => _showSuggestions = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p['id'])),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: const BorderSide(color: Colors.grey),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        children: [
          // 🔍 Thanh tìm kiếm chính
          TextField(
            controller: _controller,
            focusNode: _focus,
            textInputAction: TextInputAction.search, // ✅ Cho Enter hoạt động
            onChanged: _onChanged,
            onSubmitted: _handleSubmit, // ✅ Sửa lỗi Enter không truyền nội dung
            onTap: () {
              if (_suggestions.isNotEmpty) {
                setState(() => _showSuggestions = true);
              }
            },
            decoration: InputDecoration(
              hintText: "Tìm kiếm sản phẩm...",
              prefixIcon: IconButton(
                icon: const Icon(Icons.search, color: Colors.black54),
                onPressed: () => _handleSubmit(_controller.text), // ✅ Bấm icon search cũng truyền keyword
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: Colors.white,
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: Colors.black, width: 1.5),
              ),
            ),
          ),

          // 🧾 Danh sách gợi ý
          if (_showSuggestions && _suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: _suggestions.map((p) {
                  final name = p['name'] ?? 'Sản phẩm';
                  final price = p['price'] != null
                      ? '${p['price'].toString()} đ'
                      : '';
                  final img = _getSafeImage(p['images']);

                  return InkWell(
                    onTap: () => _handleSelect(p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.black12, width: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              img,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 40,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (price.isNotEmpty)
                                  Text(
                                    price,
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
