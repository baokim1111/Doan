import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  final String? keyword; // 🟢 thêm dòng này

  const ProductsScreen({super.key, this.keyword}); // 🟢 thêm constructor
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> products = [];
  bool loading = true;

  String? category;
  String? brand;
  double? minPrice;
  double? maxPrice;
  String? sort; // 'asc' | 'desc' | null

  List<String> categories = [];
  List<String> brands = [];

  @override
  void initState() {
    super.initState();
    _loadFilterData();
    _fetchProducts();
  }

  // ===== Helpers =====
  double _effectivePrice(Product p) {
    final base = p.price;
    final fp = p.finalPrice;
    return (fp > 0 && fp < base) ? fp : base;
  }

  // ===== Fetch dropdown data =====
  Future<void> _loadFilterData() async {
    try {
      final res1 = await http.get(Uri.parse('${ApiConfig.baseUrl}/category'));
      final res2 = await http.get(Uri.parse('${ApiConfig.baseUrl}/brand'));
      if (res1.statusCode == 200 && res2.statusCode == 200) {
        setState(() {
          categories =
              (jsonDecode(res1.body) as List).map((e) => e['name'].toString()).toList();
          brands =
              (jsonDecode(res2.body) as List).map((e) => e['name'].toString()).toList();
        });
      }
    } catch (e) {
      debugPrint("❌ Lỗi tải dữ liệu filter: $e");
    }
  }

  // ===== Fetch products then filter/sort on client (by effective price) =====
  Future<void> _fetchProducts() async {
    setState(() => loading = true);

    try {
String url = '${ApiConfig.baseUrl}/product';
if (widget.keyword != null && widget.keyword!.isNotEmpty) {
  // ✅ nếu có từ khóa thì truyền vào query param
  final encoded = Uri.encodeQueryComponent(widget.keyword!);
  url = '$url?name=$encoded';
}
final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<dynamic> raw = [];
        if (data is List) raw = data;
        else if (data is Map && data['items'] is List) raw = data['items'];

        var list = raw
            .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        // Lọc theo category/brand (tạm dựa vào shortDesc/longDesc như trước)
        if (category != null && category!.isNotEmpty) {
          final kw = category!.toLowerCase();
          list = list.where((p) => (p.longDesc ?? '').toLowerCase().contains(kw)).toList();
        }
        if (brand != null && brand!.isNotEmpty) {
          final kw = brand!.toLowerCase();
          list = list.where((p) => (p.shortDesc ?? '').toLowerCase().contains(kw)).toList();
        }

        // Lọc theo giá HIỂN THỊ
        if (minPrice != null) {
          list = list.where((p) => _effectivePrice(p) >= minPrice!).toList();
        }
        if (maxPrice != null) {
          list = list.where((p) => _effectivePrice(p) <= maxPrice!).toList();
        }

        // Sắp xếp theo giá HIỂN THỊ
        if (sort == 'asc') {
          list.sort((a, b) => _effectivePrice(a).compareTo(_effectivePrice(b)));
        } else if (sort == 'desc') {
          list.sort((a, b) => _effectivePrice(b).compareTo(_effectivePrice(a)));
        }

        setState(() => products = list);
      } else {
        debugPrint("❌ Lỗi API: ${res.body}");
        setState(() => products = []);
      }
    } catch (e) {
      debugPrint("❌ Lỗi tải sản phẩm: $e");
      setState(() => products = []);
    }

    setState(() => loading = false);
  }

  void _openFilter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final minCtrl = TextEditingController(text: minPrice?.toString() ?? '');
        final maxCtrl = TextEditingController(text: maxPrice?.toString() ?? '');
        String? tempSort = sort;
        String? tempCategory = category;
        String? tempBrand = brand;

        return StatefulBuilder(builder: (context, setLocal) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                const Text("🧩 Bộ lọc sản phẩm",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                // Danh mục
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Danh mục"),
                  value: tempCategory,
                  items: [
                    const DropdownMenuItem(value: null, child: Text("Tất cả")),
                    ...categories.map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  ],
                  onChanged: (v) => setLocal(() => tempCategory = v),
                ),
                const SizedBox(height: 10),

                // Thương hiệu
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Thương hiệu"),
                  value: tempBrand,
                  items: [
                    const DropdownMenuItem(value: null, child: Text("Tất cả")),
                    ...brands.map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  ],
                  onChanged: (v) => setLocal(() => tempBrand = v),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Giá thấp nhất"),
                ),
                TextField(
                  controller: maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Giá cao nhất"),
                ),
                const SizedBox(height: 16),

                const Text("Sắp xếp theo giá",
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tempSort == 'asc'
                              ? Colors.amber.shade700
                              : Colors.grey.shade200,
                          foregroundColor:
                              tempSort == 'asc' ? Colors.white : Colors.black87,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: () => setLocal(() => tempSort = 'asc'),
                        icon: const Icon(Icons.arrow_upward, size: 18),
                        label: const Text("Tăng dần"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tempSort == 'desc'
                              ? Colors.amber.shade700
                              : Colors.grey.shade200,
                          foregroundColor:
                              tempSort == 'desc' ? Colors.white : Colors.black87,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: () => setLocal(() => tempSort = 'desc'),
                        icon: const Icon(Icons.arrow_downward, size: 18),
                        label: const Text("Giảm dần"),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tempSort == null
                              ? Colors.amber.shade700
                              : Colors.grey.shade200,
                          foregroundColor:
                              tempSort == null ? Colors.white : Colors.black87,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onPressed: () => setLocal(() => tempSort = null),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text("Mặc định"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),
                ElevatedButton.icon(
                  icon: const Icon(Icons.filter_alt),
                  label: const Text("Áp dụng"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      category = tempCategory;
                      brand = tempBrand;
                      sort = tempSort;
                      minPrice = double.tryParse(minCtrl.text);
                      maxPrice = double.tryParse(maxCtrl.text);
                    });
                    Navigator.pop(ctx);
                    _fetchProducts();
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      category = null;
                      brand = null;
                      minPrice = null;
                      maxPrice = null;
                      sort = null;
                    });
                    Navigator.pop(ctx);
                    _fetchProducts();
                  },
                  child: const Text("Đặt lại"),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
        onPressed: _openFilter,
        child: const Icon(Icons.filter_alt),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : products.isEmpty
              ? const Center(child: Text("Không tìm thấy sản phẩm nào."))
              : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: products
                          .map((p) => SizedBox(
                                width: (width - 30) / 2,
                                child: ProductCard(product: p),
                              ))
                          .toList(),
                    ),
                  ),
                ),
    );
  }
}
