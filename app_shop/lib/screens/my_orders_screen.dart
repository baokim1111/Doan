import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  bool loading = true;
  List<dynamic> orders = [];
  Map<String, dynamic>? selected;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/order'),
        headers: {'Authorization': 'Bearer $token'},
      );
      setState(() => orders = jsonDecode(res.body));
    } catch (e) {
      debugPrint("❌ Lỗi tải đơn hàng: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _fetchDetail(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/order/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      setState(() => selected = jsonDecode(res.body));
    } catch (e) {
      debugPrint("❌ Lỗi chi tiết: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🧾 Đơn hàng của bạn')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
              ? const Center(child: Text('Bạn chưa có đơn hàng nào'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: orders.length,
                  itemBuilder: (context, i) {
                    final o = orders[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(o['code'] ?? ''),
                        subtitle: Text(
                            "${o['fulfillmentStatus']} / ${o['paymentStatus']}"),
                        trailing: Text(
                          "${o['grandTotal']?.toString() ?? ''} ₫",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () async {
                          await _fetchDetail(o['id']);
                          if (!mounted) return;
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text("Đơn ${selected?['code']}"),
                              content: selected == null
                                  ? const CircularProgressIndicator()
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                            "Ngày: ${selected?['createdAt'] ?? ''}"),
                                        const Divider(),
                                        ...(selected?['items'] ?? [])
                                            .map<Widget>(
                                              (it) => ListTile(
                                                dense: true,
                                                title: Text(it['name']),
                                                subtitle: Text(
                                                    "SL: ${it['qty']}  |  ${it['price']}₫"),
                                              ),
                                            )
                                            .toList(),
                                      ],
                                    ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Đóng"),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
