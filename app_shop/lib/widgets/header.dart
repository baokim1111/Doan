import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import '../screens/products_screen.dart';

class Header extends StatefulWidget {
  final String userName;
  final VoidCallback? onLogout;

  const Header({
    super.key,
    required this.userName,
    this.onLogout,
  });

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> with SingleTickerProviderStateMixin {
  bool _showSearch = false;
  late AnimationController _anim;
  late Animation<double> _fade;
  final TextEditingController _controller = TextEditingController();

  List<dynamic> _suggestions = [];
  bool _loadingSuggest = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    if (_showSearch) {
      _anim.reverse();
      Future.delayed(
        const Duration(milliseconds: 300),
        () => setState(() => _showSearch = false),
      );
    } else {
      setState(() => _showSearch = true);
      _anim.forward();
    }
  }

  /// 🧩 Parser an toàn cho dữ liệu API trả về
  List<dynamic> _parseItems(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      final inner = data['items'];
      if (inner is List) return inner;
      if (inner != null) return [inner];
    }
    return const [];
  }

  /// 🧩 Lấy ảnh an toàn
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

  /// 📡 API gợi ý sản phẩm
  Future<void> _fetchSuggestions(String q) async {
    final keyword = q.trim();
    if (keyword.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    setState(() => _loadingSuggest = true);
    try {
      final res =
          await http.get(Uri.parse('${ApiConfig.baseUrl}/product?name=$keyword'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final items = _parseItems(data);
        setState(() {
          _suggestions = items.take(5).toList();
        });
      } else {
        debugPrint('❌ Search error: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      debugPrint('❌ Search suggestion error: $e');
    } finally {
      if (mounted) setState(() => _loadingSuggest = false);
    }
  }

  /// 🔍 Khi Enter → mở trang ProductsScreen và truyền đúng keyword
  void _goToSearch(String keyword) {
    final k = keyword.trim().isNotEmpty
        ? keyword.trim()
        : _controller.text.trim(); // ✅ fallback nếu onSubmitted trả rỗng
    if (k.isEmpty) return;

    _toggleSearch();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductsScreen(keyword: k)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE0F7FA), // 🌊 xanh nhạt
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ===== DÒNG 1: Logo =====
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "LATN",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(color: Colors.lightBlueAccent, blurRadius: 8)
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ===== DÒNG 2: Lời chào + icon =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    const Icon(Icons.person_outline,
                        color: Colors.black87, size: 22),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Xin chào, ${widget.userName}",
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 🧩 Nhóm icon phải
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.black87),
                    onPressed: _toggleSearch,
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.black87),
                    onPressed: () => Navigator.pushNamed(context, '/wishlist'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.shopping_bag_outlined,
                        color: Colors.black87),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                     // 🆕 Thêm icon hồ sơ cá nhân
    IconButton(
      icon: const Icon(Icons.account_circle_outlined, color: Colors.black87),
      tooltip: 'Hồ sơ cá nhân',
      onPressed: () => Navigator.pushNamed(context, '/profile'),
    ),
                  if (widget.onLogout != null)
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.black87),
                      onPressed: widget.onLogout,
                    ),
                ],
              ),
            ],
          ),

          // ===== THANH TÌM KIẾM (fade in/out) =====
          if (_showSearch)
            FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.blueGrey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            style: const TextStyle(color: Colors.black87),
                            decoration: const InputDecoration(
                              hintText: "Tìm kiếm sản phẩm...",
                              hintStyle: TextStyle(color: Colors.grey),
                              border: InputBorder.none,
                            ),
                            onChanged: _fetchSuggestions,
                            onSubmitted: _goToSearch, // ✅ fix Enter
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.blueGrey),
                          onPressed: _toggleSearch,
                        ),
                      ],
                    ),
                  ),

                  // 🧩 Danh sách gợi ý
                  if (_suggestions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: Column(
                        children: _suggestions.map((p) {
                          final img = _getSafeImage(p['images']);
                          return ListTile(
                            dense: true,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                img,
                                width: 45,
                                height: 45,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              ),
                            ),
                            title: Text(
                              p['name'] ?? '',
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              "${p['price']}₫",
                              style: const TextStyle(
                                  color: Colors.redAccent, fontSize: 12),
                            ),
                            onTap: () {
                              _toggleSearch();
                              Navigator.pushNamed(
                                  context, '/product/${p['id']}');
                            },
                          );
                        }).toList(),
                      ),
                    ),

                  if (_loadingSuggest)
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.blue,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
