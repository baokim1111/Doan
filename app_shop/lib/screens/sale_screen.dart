import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  List<Product> products = [];
  bool loading = true;

  String? categoryId;
  String? brandId;
  String? minPriceText;
  String? maxPriceText;
  String? sort; // 'asc' | 'desc' | null

  List<String> categories = [];
  List<String> brands = [];

  @override
  void initState() {
    super.initState();
    _loadFilterData();
    _fetchSaleProducts();
  }

  double _effectivePrice(Product p) {
    final base = p.price;
    final fp = p.finalPrice;
    return (fp > 0 && fp < base) ? fp : base;
  }

  bool _isOnSale(Product p) {
    final base = p.price;
    final fp = p.finalPrice;
    final compare = p.compareAt ?? 0;
    return (compare > base) || (fp > 0 && fp < base);
  }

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
      debugPrint("❌ Lỗi tải filter: $e");
    }
  }

  Future<void> _fetchSaleProducts() async {
    setState(() => loading = true);

    try {
      final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/product'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<dynamic> raw = [];
        if (data is List) raw = data;
        else if (data is Map && data['items'] is List) raw = data['items'];

        var list = raw
            .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        // chỉ giữ sản phẩm đang SALE
        list = list.where(_isOnSale).toList();

        // lọc text đơn giản theo tên brand/category nếu cần (giống client cũ)
        if (categoryId != null && categoryId!.isNotEmpty) {
          final kw = categoryId!.toLowerCase();
          list = list.where((p) => (p.longDesc ?? '').toLowerCase().contains(kw)).toList();
        }
        if (brandId != null && brandId!.isNotEmpty) {
          final kw = brandId!.toLowerCase();
          list = list.where((p) => (p.shortDesc ?? '').toLowerCase().contains(kw)).toList();
        }

        // lọc theo giá HIỂN THỊ
        final minP = double.tryParse(minPriceText ?? '');
        final maxP = double.tryParse(maxPriceText ?? '');
        if (minP != null) list = list.where((p) => _effectivePrice(p) >= minP).toList();
        if (maxP != null) list = list.where((p) => _effectivePrice(p) <= maxP).toList();

        // sort theo giá HIỂN THỊ
        if (sort == 'asc') {
          list.sort((a, b) => _effectivePrice(a).compareTo(_effectivePrice(b)));
        } else if (sort == 'desc') {
          list.sort((a, b) => _effectivePrice(b).compareTo(_effectivePrice(a)));
        }

        setState(() => products = list);
      } else {
        debugPrint('❌ API error: ${res.body}');
        setState(() => products = []);
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải sản phẩm sale: $e');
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
        final minCtrl = TextEditingController(text: minPriceText ?? '');
        final maxCtrl = TextEditingController(text: maxPriceText ?? '');
        String? tSort = sort;
        String? tCat = categoryId;
        String? tBrand = brandId;

        return StatefulBuilder(builder: (context, setLocal) {
          Color sel(bool on) => on ? Colors.amber.shade700 : Colors.grey.shade200;
          Color fgd(bool on) => on ? Colors.white : Colors.black87;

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
                const Text('🧩 Bộ lọc sản phẩm giảm giá',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Danh mục"),
                  value: tCat,
                  items: [
                    const DropdownMenuItem(value: null, child: Text("Tất cả")),
                    ...categories.map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  ],
                  onChanged: (v) => setLocal(() => tCat = v),
                ),
                const SizedBox(height: 10),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Thương hiệu"),
                  value: tBrand,
                  items: [
                    const DropdownMenuItem(value: null, child: Text("Tất cả")),
                    ...brands.map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  ],
                  onChanged: (v) => setLocal(() => tBrand = v),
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

                Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sel(tSort == 'asc'),
                        foregroundColor: fgd(tSort == 'asc'),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => setLocal(() => tSort = 'asc'),
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      label: const Text('Tăng dần'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sel(tSort == 'desc'),
                        foregroundColor: fgd(tSort == 'desc'),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => setLocal(() => tSort = 'desc'),
                      icon: const Icon(Icons.arrow_downward, size: 18),
                      label: const Text('Giảm dần'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: sel(tSort == null),
                        foregroundColor: fgd(tSort == null),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => setLocal(() => tSort = null),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Mặc định'),
                    ),
                  ),
                ]),

                const SizedBox(height: 25),
                ElevatedButton.icon(
                  icon: const Icon(Icons.filter_alt),
                  label: const Text('Áp dụng'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      categoryId = tCat;
                      brandId = tBrand;
                      sort = tSort;
                      minPriceText = minCtrl.text.isEmpty ? null : minCtrl.text;
                      maxPriceText = maxCtrl.text.isEmpty ? null : maxCtrl.text;
                    });
                    Navigator.pop(ctx);
                    _fetchSaleProducts();
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      categoryId = null;
                      brandId = null;
                      minPriceText = null;
                      maxPriceText = null;
                      sort = null;
                    });
                    Navigator.pop(ctx);
                    _fetchSaleProducts();
                  },
                  child: const Text('Đặt lại'),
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
              ? const Center(child: Text('Hiện chưa có sản phẩm giảm giá.'))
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
