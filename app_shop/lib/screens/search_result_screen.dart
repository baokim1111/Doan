import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class SearchResultScreen extends StatefulWidget {
  final String keyword;
  const SearchResultScreen({super.key, required this.keyword});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  List<Product> products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => loading = true);
    try {
      final res = await ApiClient.get('/product?name=${widget.keyword}');
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          products = data.map((e) => Product.fromJson(e)).toList();
        });
      }
    } catch (e) {
      debugPrint('❌ Lỗi tìm kiếm: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Kết quả: "${widget.keyword}"')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : products.isEmpty
              ? const Center(child: Text('Không tìm thấy sản phẩm nào.'))
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: products
                        .map((p) => SizedBox(
                              width: MediaQuery.of(context).size.width / 2 - 20,
                              child: ProductCard(product: p),
                            ))
                        .toList(),
                  ),
                ),
    );
  }
}
