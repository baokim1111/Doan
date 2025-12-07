import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';

class FilterDrawer extends StatefulWidget {
  final Map<String, dynamic>? initialFilters;
  final Function(Map<String, dynamic>) onApply;

  const FilterDrawer({
    super.key,
    this.initialFilters,
    required this.onApply,
  });

  @override
  State<FilterDrawer> createState() => _FilterDrawerState();
}

class _FilterDrawerState extends State<FilterDrawer> {
  List<String> categories = [];
  List<String> brands = [];
  List<String> colors = [];
  List<String> sizes = [];

  String? category;
  String? brand;
  String? color;
  String? size;
  String? minPrice;
  String? maxPrice;
  String sortOrder = "desc";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadFilters();
  }

  Future<void> _loadFilters() async {
    try {
      final responses = await Future.wait([
        http.get(Uri.parse('${ApiConfig.baseUrl}/category')),
        http.get(Uri.parse('${ApiConfig.baseUrl}/brand')),
        http.get(Uri.parse('${ApiConfig.baseUrl}/product/colors')),
        http.get(Uri.parse('${ApiConfig.baseUrl}/product/sizes')),
      ]);

      if (responses.every((r) => r.statusCode == 200)) {
        setState(() {
          categories = (jsonDecode(responses[0].body) as List)
              .map((e) => e['name'].toString())
              .toList();
          brands = (jsonDecode(responses[1].body) as List)
              .map((e) => e['name'].toString())
              .toList();
          colors = (jsonDecode(responses[2].body) as List)
              .map((e) => e.toString())
              .toList();
          sizes = (jsonDecode(responses[3].body) as List)
              .map((e) => e.toString())
              .toList();
        });
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải dữ liệu bộ lọc: $e');
    }
    setState(() => loading = false);
  }

  void _apply() {
    final filters = <String, dynamic>{
      if (category != null && category!.isNotEmpty) 'category': category,
      if (brand != null && brand!.isNotEmpty) 'brand': brand,
      if (color != null && color!.isNotEmpty) 'color': color,
      if (size != null && size!.isNotEmpty) 'size': size,
      if (minPrice != null && minPrice!.isNotEmpty) 'minPrice': minPrice,
      if (maxPrice != null && maxPrice!.isNotEmpty) 'maxPrice': maxPrice,
      'sortOrder': sortOrder,
    };
    widget.onApply(filters);
    Navigator.pop(context);
  }

  void _reset() {
    setState(() {
      category = null;
      brand = null;
      color = null;
      size = null;
      minPrice = null;
      maxPrice = null;
      sortOrder = "desc";
    });
    widget.onApply({});
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF9EC), // nền vàng nhạt
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== Header =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        '🧩 Bộ lọc sản phẩm',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                      Icon(Icons.filter_alt, color: Colors.black54),
                    ],
                  ),
                  const Divider(thickness: 1, color: Colors.amber),
                  const SizedBox(height: 10),

                  // ===== Dropdown Danh mục =====
                  _buildDropdown(
                    label: "Danh mục",
                    value: category,
                    items: categories,
                    onChanged: (v) => setState(() => category = v),
                  ),

                  _buildDropdown(
                    label: "Thương hiệu",
                    value: brand,
                    items: brands,
                    onChanged: (v) => setState(() => brand = v),
                  ),

                  _buildDropdown(
                    label: "Màu sắc",
                    value: color,
                    items: colors,
                    onChanged: (v) => setState(() => color = v),
                  ),

                  _buildDropdown(
                    label: "Kích thước",
                    value: size,
                    items: sizes,
                    onChanged: (v) => setState(() => size = v),
                  ),

                  const SizedBox(height: 10),

                  // ===== Giá =====
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Giá thấp nhất",
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) => minPrice = v,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Giá cao nhất",
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (v) => maxPrice = v,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ===== Sort Order =====
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Sắp xếp theo ngày tạo",
                      border: OutlineInputBorder(),
                    ),
                    value: sortOrder,
                    items: const [
                      DropdownMenuItem(value: "desc", child: Text("Mới nhất")),
                      DropdownMenuItem(value: "asc", child: Text("Cũ nhất")),
                    ],
                    onChanged: (v) => setState(() => sortOrder = v ?? "desc"),
                  ),

                  const SizedBox(height: 20),

                  // ===== Buttons =====
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _apply,
                      icon: const Icon(Icons.filter_alt),
                      label: const Text("Áp dụng"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.amber,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.black),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text("Đặt lại"),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        value: value,
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
