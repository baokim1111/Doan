import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class Promotion {
  final String id;
  final String name;
  final String type; // fixed | percentage
  final num value;
  final num? minOrderTotal;
  final String startAt;
  final String endAt;
  final int usageLimit;
  final int used;
  final Map<String, dynamic> scope;

  Promotion({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.minOrderTotal,
    required this.startAt,
    required this.endAt,
    required this.usageLimit,
    required this.used,
    required this.scope,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      value: json['value'],
      minOrderTotal: json['minOrderTotal'],
      startAt: json['startAt'],
      endAt: json['endAt'],
      usageLimit: json['usageLimit'],
      used: json['used'],
      scope: json['scopeJson'] ?? {},
    );
  }
}

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  List<Promotion> promos = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPromotions();
  }

  Future<void> loadPromotions() async {
    try {
      setState(() => loading = true);
      final res = await ApiClient.get('/promotions');
      if (res.statusCode == 200) {
        final List raw = jsonDecode(res.body);
        final active = raw
            .where((e) => e['status'] == 'ACTIVE')
            .map((e) => Promotion.fromJson(e))
            .toList();
        setPromotions(active);
      }
    } catch (e) {
      debugPrint("❌ Lỗi tải khuyến mãi: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  void setPromotions(List<Promotion> list) {
    promos = list;
    setState(() {});
  }

  String formatDate(String iso) {
    final d = DateTime.parse(iso);
    return "${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}";
  }

  String renderDiscount(Promotion p) {
    if (p.type == "fixed") {
      return "Giảm ${p.value.toStringAsFixed(0)}₫";
    }
    return "Giảm ${p.value}%";
  }

  String renderCondition(Promotion p) {
    final scope = p.scope;

    final List brandIds = scope["brandIds"] ?? [];
    final List categoryIds = scope["categoryIds"] ?? [];
    final minPrice = scope["minPrice"];
    final maxPrice = scope["maxPrice"];

    List<String> parts = [];

    if (categoryIds.isNotEmpty) {
      parts.add("Danh mục áp dụng (${categoryIds.length})");
    }
    if (brandIds.isNotEmpty) {
      parts.add("Thương hiệu (${brandIds.length})");
    }
    if (minPrice != null) {
      parts.add("Giá tối thiểu: ${minPrice.toString()}₫");
    }
    if (maxPrice != null) {
      parts.add("Giá tối đa: ${maxPrice.toString()}₫");
    }

    return parts.isEmpty ? "Áp dụng toàn bộ sản phẩm" : parts.join(" • ");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          "Khuyến mãi",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 1,
        backgroundColor: Colors.red,
      ),
      body: RefreshIndicator(
        onRefresh: loadPromotions,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : promos.isEmpty
                ? const Center(
                    child: Text("Hiện chưa có chương trình khuyến mãi."),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: promos.length,
                    itemBuilder: (_, i) => _promotionCard(promos[i]),
                  ),
      ),
    );
  }

  Widget _promotionCard(Promotion p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 6),

          Text(
            renderDiscount(p),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            "Thời gian: ${formatDate(p.startAt)} → ${formatDate(p.endAt)}",
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),

          const SizedBox(height: 6),

          Text(
            renderCondition(p),
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
          ),

          if (p.minOrderTotal != null) ...[
            const SizedBox(height: 6),
            Text(
              "Đơn hàng tối thiểu: ${p.minOrderTotal!.toStringAsFixed(0)}₫",
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            )
          ],

          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade300),

 

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
              onPressed: () {
                Navigator.pushNamed(context, "/voucher-wallet");
              },
              child: const Text("Xem voucher"),
            ),
          )
        ],
      ),
    );
  }
}
