import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../services/api_client.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> topProducts = [];
  List<Product> newestProducts = [];
  bool loading = true;

  late YoutubePlayerController _youtubeController;

  @override
  void initState() {
    super.initState();

    // 🎬 Khởi tạo YouTube player (thay WebView)
    _youtubeController = YoutubePlayerController(
      initialVideoId: YoutubePlayer.convertUrlToId(
            'https://www.youtube.com/watch?v=_ni7ZmJHN84',
          ) ??
          '',
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        loop: true,
        hideControls: true,
        disableDragSeek: true,
      ),
    );

    _loadProducts();
  }

  @override
  void dispose() {
    _youtubeController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => loading = true);
    try {
      final resTop = await ApiClient.get('/product/top-popular');
      final resNew = await ApiClient.get('/product/newest');
      if (resTop.statusCode == 200 && resNew.statusCode == 200) {
        final List topData = jsonDecode(resTop.body);
        final List newData = jsonDecode(resNew.body);
        setState(() {
          topProducts = topData.map((e) => Product.fromJson(e)).toList();
          newestProducts = newData.map((e) => Product.fromJson(e)).toList();
        });
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải sản phẩm: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: RefreshIndicator(
        onRefresh: _loadProducts,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🎬 Banner video YouTube
              //_buildVideoBanner(),

              const SizedBox(height: 24),

              // 🔥 Bán chạy nhất
              _sectionTitle('🔥 Bán chạy nhất'),
              loading
                  ? const Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    )
                  : _buildProductGrid(topProducts),

              const SizedBox(height: 48),

              // 🎁 Banner khuyến mãi giữa
              _buildPromoBanner(),

              const SizedBox(height: 48),

              // 🆕 Hàng mới về
              _sectionTitle('🆕 Hàng mới về'),
              loading
                  ? const Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    )
                  : _buildProductGrid(newestProducts),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  // ===== Tiêu đề Section =====
  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: -0.3,
            ),
          ),
        ),
      );

  // ===== Lưới sản phẩm =====
  Widget _buildProductGrid(List<Product> list) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Chưa có sản phẩm.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: list
            .map((p) => SizedBox(
                  width: MediaQuery.of(context).size.width / 2 - 20,
                  child: ProductCard(product: p),
                ))
            .toList(),
      ),
    );
  }

  // ===== Banner Video (YouTube gốc, full ngang) =====
  // ignore: unused_element
  Widget _buildVideoBanner() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          YoutubePlayer(
            controller: _youtubeController,
            showVideoProgressIndicator: false,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Text(
                  'LATN ORIGINAL',
                  style: TextStyle(
                    fontSize: 14,
                    letterSpacing: 3,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  '“ĐƯỢC CHỌN VÀ CHỌN PHONG CÁCH CỦA RIÊNG MÌNH”',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Nơi thời trang không chỉ là quần áo — mà là tuyên ngôn cá tính.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Banner khuyến mãi giữa =====
  Widget _buildPromoBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: const DecorationImage(
          image: NetworkImage(
              'https://anhdepfree.com/wp-content/uploads/2022/09/3d-background-red-black_24546966701.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Hãy khám phá các chương trình khuyến mãi tuyệt vời ở đây',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 16),
        ElevatedButton(
  onPressed: () {
    Navigator.pushNamed(context, "/promotions");
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.red.shade700,
    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
    ),
    elevation: 8,
    shadowColor: Colors.redAccent,
  ),
  child: const Text(
    'Khám phá ngay',
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    ),
  ),
),

          ],
        ),
      ),
    );
  }
}
