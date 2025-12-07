import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class NewProductsScreen extends StatefulWidget {
  const NewProductsScreen({super.key});

  @override
  State<NewProductsScreen> createState() => _NewProductsScreenState();
}

class _NewProductsScreenState extends State<NewProductsScreen> {
  List<Product> products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchNewest();
  }

  Future<void> _fetchNewest() async {
    try {
      final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/product/newest'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<dynamic> list = [];

        if (data is List) {
          list = data;
        } else if (data is Map && data.containsKey('items')) {
          list = data['items'];
        }

        setState(() {
          products = list
              .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        });
      }
    } catch (e) {
      debugPrint("❌ Lỗi tải hàng mới: $e");
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : products.isEmpty
              ? const Center(child: Text("Chưa có sản phẩm mới."))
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
