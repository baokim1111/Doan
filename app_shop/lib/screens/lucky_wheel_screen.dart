import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_config.dart';

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen> {
  // ================= Data =================
  final List<Map<String, dynamic>> boxes = [
    {"id": 0, "icon": "🎟️", "label": "Voucher đặc biệt", "type": "voucher"},
    {"id": 1, "icon": "🎁", "label": "Quà bí ẩn", "type": "gift"},
    {"id": 2, "icon": "😢", "label": "Hẹn lần sau", "type": "lose"},
    {"id": 3, "icon": "🎁", "label": "Quà bất ngờ", "type": "gift"},
    {"id": 4, "center": true}, // ô giữa
    {"id": 5, "icon": "🎟️", "label": "Voucher cao cấp", "type": "voucher"},
    {"id": 6, "icon": "🎁", "label": "Quà VIP", "type": "gift"},
    {"id": 7, "icon": "🎟️", "label": "Voucher ngẫu nhiên", "type": "voucher"},
    {"id": 8, "icon": "😢", "label": "Chúc may mắn", "type": "lose"},
  ];

  int activeIndex = -1;
  bool spinning = false;
  String resultText = "";
  bool showPopup = false;

  void startSpin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) {
      _showSnack("⚠️ Bạn cần đăng nhập để quay thưởng!");
      return;
    }

    if (spinning) return;

    setState(() {
      spinning = true;
      showPopup = false;
    });

    int index = 0;
    int cycles = 0;
    int totalCycles = 25 + Random().nextInt(12);
    int speed = 80;

    final timer = Stopwatch()..start();

    Future.doWhile(() async {
      await Future.delayed(Duration(milliseconds: speed));

      setState(() => activeIndex = index);

      index = (index + 1) % boxes.length;
      cycles++;

      if (cycles > totalCycles - 10) speed += 30;

      if (cycles > totalCycles) {
        // Kết thúc
        spinning = false;

        int result = (index - 1 + boxes.length) % boxes.length;

        // ❗ Không bao giờ trúng ô giữa (ID = 4)
        if (result == 4) {
          final valid = boxes.map((e) => e["id"] as int).where((id) => id != 4).toList();
          result = valid[Random().nextInt(valid.length)];
          setState(() => activeIndex = result);
        }

        await _handlePrize(boxes[result]);

        setState(() => showPopup = true);

        return false;
      }

      return true;
    });
  }

  // ================= Prize Handler =================
  Future<void> _handlePrize(Map<String, dynamic> box) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    try {
      if (box["type"] == "lose") {
        resultText = "😢 Chúc bạn may mắn lần sau!";
      }

      if (box["type"] == "voucher") {
        final res = await http.get(
          Uri.parse("${ApiConfig.baseUrl}/coupon/random"),
          headers: {"Authorization": "Bearer $token"},
        );
        final data = jsonDecode(res.body);
        resultText = "🎟️ Bạn nhận được voucher: ${data['code'] ?? '???'}";
      }

      if (box["type"] == "gift") {
        final res = await http.get(
          Uri.parse("${ApiConfig.baseUrl}/product"),
          headers: {"Authorization": "Bearer $token"},
        );

        final list = jsonDecode(res.body) as List<dynamic>;
        final randomProduct = list[Random().nextInt(list.length)];

        await http.post(
          Uri.parse("${ApiConfig.baseUrl}/cart/free/${randomProduct["id"]}"),
          headers: {"Authorization": "Bearer $token"},
        );

        resultText = "🎁 Bạn nhận miễn phí: ${randomProduct["name"]}";
      }
    } catch (e) {
      resultText = "❌ Lỗi xử lý phần thưởng!";
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff000915),
      appBar: AppBar(
        title: const Text("🎯 Vòng quay may mắn LATN"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                "Quay để nhận quà!",
                style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // ==== Grid 3×3 ====
              Center(
                child: Container(
                  width: 340,
                  height: 340,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.blueGrey.shade900.withOpacity(0.3),
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: boxes.length,
                    itemBuilder: (context, i) {
                      final b = boxes[i];
                      final active = activeIndex == i;

                      if (b["center"] == true) {
                        return GestureDetector(
                          onTap: spinning ? null : startSpin,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: spinning ? Colors.grey : Colors.amber,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amberAccent.withOpacity(0.8),
                                  blurRadius: active ? 20 : 10,
                                  spreadRadius: active ? 3 : 1,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                spinning ? "⏳" : "QUAY",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: const Color(0xff012b45),
                          border: Border.all(
                            color: active ? Colors.cyanAccent : Colors.blueGrey,
                            width: active ? 4 : 2,
                          ),
                          boxShadow: active
                              ? [BoxShadow(color: Colors.cyanAccent, blurRadius: 14)]
                              : [],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(b["icon"], style: const TextStyle(fontSize: 32)),
                              const SizedBox(height: 4),
                              Text(
                                b["label"],
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),

          // ===== POPUP KẾT QUẢ =====
          if (showPopup)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => showPopup = false),
                child: Container(
                  color: Colors.black54,
                  child: Center(
                    child: Container(
                      width: 300,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "🎉 Kết quả",
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.amber),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            resultText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 17),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => setState(() => showPopup = false),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                            child: const Text("OK", style: TextStyle(color: Colors.black)),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
