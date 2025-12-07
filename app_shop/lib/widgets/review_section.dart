import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_config.dart';
import '../screens/login_screen.dart';

class ReviewSection extends StatefulWidget {
  final String productId;
  const ReviewSection({super.key, required this.productId});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  List<dynamic> reviews = [];
  double avgRating = 0;
  int totalCount = 0;
  bool loading = true;
  bool sending = false;

  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController contentCtrl = TextEditingController();
  int selectedRating = 5;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
    _fetchReviews();
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// ⭐ Tổng hợp rating
  Future<void> _fetchSummary() async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/review/product/${widget.productId}/summary'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          avgRating = double.tryParse(data['average'].toString()) ?? 0;
          totalCount = data['count'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải summary: $e');
    }
  }

  /// 📋 Danh sách review
  Future<void> _fetchReviews() async {
    setState(() => loading = true);
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/review?productId=${widget.productId}&status=APPROVED&sort=newest'),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() => reviews = (data['items'] ?? data) as List);
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải review: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  /// ✍️ Gửi đánh giá
  Future<void> _submitReview() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('userId');

    if (token == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để gửi đánh giá.')),
      );
      // 🟡 Điều hướng sang login
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    if (contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung đánh giá.')),
      );
      return;
    }

    setState(() => sending = true);
    try {
      final body = jsonEncode({
        'productId': widget.productId,
        'userId': userId, // 🟢 gửi userId đúng yêu cầu backend
        'rating': selectedRating,
        'title': titleCtrl.text.trim(),
        'content': contentCtrl.text.trim(),
      });

      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/review'),
        headers: await _headers(),
        body: body,
      );

      if (res.statusCode == 201 || res.statusCode == 200) {
        titleCtrl.clear();
        contentCtrl.clear();
        selectedRating = 5;
        await _fetchSummary();
        await _fetchReviews();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Gửi đánh giá thành công!')),
        );
      } else {
        debugPrint('❌ ${res.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể gửi đánh giá.')),
        );
      }
    } catch (e) {
      debugPrint('❌ Lỗi gửi đánh giá: $e');
    } finally {
      setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Divider(height: 30),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Đánh giá & nhận xét',
              style: Theme.of(context).textTheme.titleLarge),
          if (totalCount > 0)
            Row(children: [
              const Icon(Icons.star, color: Colors.amber),
              Text(' ${avgRating.toStringAsFixed(1)} / 5 ($totalCount)'),
            ]),
        ],
      ),
      const SizedBox(height: 10),

      // 🟡 FORM
      Card(
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.grey.shade50,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Đánh giá của bạn',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  icon: Icon(Icons.star,
                      color: star <= selectedRating
                          ? Colors.amber
                          : Colors.grey.shade300),
                  onPressed: () => setState(() => selectedRating = star),
                );
              }),
            ),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: contentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Nội dung',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send),
                label: Text(sending ? 'Đang gửi...' : 'Gửi đánh giá'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: sending ? null : _submitReview,
              ),
            ),
          ]),
        ),
      ),

      // 📜 DANH SÁCH REVIEW
      if (loading)
        const Center(child: CircularProgressIndicator())
      else if (reviews.isEmpty)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Chưa có đánh giá nào.',
              style: TextStyle(color: Colors.black54)),
        )
      else
        Column(
          children: reviews.map((r) {
            final user = r['user']?['name'] ?? 'Ẩn danh';
            final rating = (r['rating'] is num)
                ? (r['rating'] as num).toInt()
                : int.tryParse(r['rating']?.toString() ?? '0') ?? 0;
            final title = r['title'] ?? '';
            final content = r['content'] ?? '';
            final createdAt = DateTime.tryParse(r['createdAt'] ?? '');
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              color: Colors.amber.shade50,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(user,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        ...List.generate(
                          5,
                          (i) => Icon(Icons.star,
                              size: 16,
                              color: i < rating
                                  ? Colors.amber
                                  : Colors.grey.shade300),
                        ),
                      ],
                    ),
                    if (title.isNotEmpty)
                      Text(title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(content),
                    if (createdAt != null)
                      Text(
                        '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
    ]);
  }
}
