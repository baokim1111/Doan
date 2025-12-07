import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';

class VoucherWalletScreen extends StatefulWidget {
  const VoucherWalletScreen({super.key});

  @override
  State<VoucherWalletScreen> createState() => _VoucherWalletScreenState();
}

class _VoucherWalletScreenState extends State<VoucherWalletScreen> {
  bool loading = true;
  List<Map<String, dynamic>> vouchers = [];

  @override
  void initState() {
    super.initState();
    _loadVouchers();
  }

  Future<void> _loadVouchers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    try {
      setState(() => loading = true);

      // 🟢 Gọi API user-coupon
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/user-coupon'),
        headers: {'Authorization': 'Bearer $token'},
      );

      final List<dynamic> rawList = jsonDecode(res.body);
      final List<Map<String, dynamic>> baseList =
          rawList.map((e) => e as Map<String, dynamic>).toList();

      // 🟡 Gọi thêm API /coupon/{code} cho từng voucher
      final List<Map<String, dynamic>> enriched =
          await Future.wait(baseList.map((v) async {
        try {
          final code = v["couponCode"];
          final detailRes = await http.get(
            Uri.parse('${ApiConfig.baseUrl}/coupon/$code'),
            headers: {'Authorization': 'Bearer $token'},
          );
          final coupon = jsonDecode(detailRes.body);
          return {...v, "coupon": coupon};
        } catch (err) {
          debugPrint("⚠️ Không lấy được coupon ${v["couponCode"]}");
          return v;
        }
      }));

      setState(() => vouchers = enriched);
    } catch (e) {
      debugPrint("❌ Lỗi tải voucher: $e");
      setState(() => vouchers = []);
    } finally {
      setState(() => loading = false);
    }
  }

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🎟️ Ví Voucher của bạn"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : vouchers.isEmpty
              ? const Center(
                  child: Text(
                    "Bạn chưa có voucher nào.\nHãy thử vận may ở 🎡 Vòng quay may mắn!",
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: vouchers.length,
                  itemBuilder: (context, i) {
                    final v = vouchers[i];
                    final c = v["coupon"];
                    if (c == null) {
                      return Card(
                        child: ListTile(
                          title: Text("🎁 ${v['couponCode']}"),
                          subtitle: const Text(
                              "Không tìm thấy thông tin chi tiết mã này."),
                        ),
                      );
                    }

                    final isExpired = DateTime.parse(c["endAt"])
                            .isBefore(DateTime.now()) ||
                        c["status"] != "ACTIVE";

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isExpired ? Colors.grey : Colors.blue,
                          width: 3,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "🎁 ${c["code"]}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text("Loại: ${c["type"]}"),
                            Text(
                              "Giá trị: ${c["type"] == "fixed" ? "${c["value"]}₫" : "${c["value"]}%"}",
                            ),
                            Text("Đơn tối thiểu: ${c["minOrderTotal"]}₫"),
                            Text(
                              "Hiệu lực: ${c["startAt"].toString().substring(0, 10)} - ${c["endAt"].toString().substring(0, 10)}",
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Chip(
                                label: Text(isExpired
                                    ? "Hết hạn"
                                    : "Còn hiệu lực"),
                                color: WidgetStatePropertyAll(
                                  isExpired ? Colors.grey : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
