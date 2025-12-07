import 'dart:convert';

/// 🖼️ Ảnh sản phẩm
class ProductImage {
  final String id;
  final String url;
  final bool isPrimary;

  ProductImage({
    required this.id,
    required this.url,
    this.isPrimary = false,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) => ProductImage(
        id: json['id'] ?? '',
        url: json['url'] ?? '',
        isPrimary: json['isPrimary'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'isPrimary': isPrimary,
      };

  static ProductImage empty() => ProductImage(id: '', url: '', isPrimary: false);
}

/// 🎁 Khuyến mãi (Promotion)
class Promotion {
  final String id;
  final String name;
  final String type; // "PERCENT" | "FIXED"
  final double value;

  Promotion({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      value: (json['value'] is int)
          ? (json['value'] as int).toDouble()
          : (json['value'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'value': value,
      };
}

/// 🧩 Biến thể sản phẩm (ProductVariant)
class ProductVariant {
  final String id;
  final String sku;
  final double? priceOverride;
  final Map<String, dynamic>? optionJson;

  // ✅ Gắn thêm để dùng được từ giỏ hàng
  final Product? product;

  ProductVariant({
    required this.id,
    required this.sku,
    this.priceOverride,
    this.optionJson,
    this.product,
  });

  /// 🎨 Màu
  String get color =>
      optionJson?['color'] ??
      optionJson?['Color'] ??
      optionJson?['màu'] ??
      '';

  /// 📏 Size
  String get size =>
      optionJson?['size'] ??
      optionJson?['Size'] ??
      optionJson?['kích thước'] ??
      '';

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? opt;
    final rawOpt = json['optionJson'];
    if (rawOpt is String) {
      try {
        opt = Map<String, dynamic>.from(jsonDecode(rawOpt));
      } catch (_) {
        opt = null;
      }
    } else if (rawOpt is Map) {
      opt = Map<String, dynamic>.from(rawOpt);
    }

    return ProductVariant(
      id: json['id'] ?? '',
      sku: json['sku'] ?? '',
      priceOverride: (json['priceOverride'] is num)
          ? (json['priceOverride'] as num).toDouble()
          : double.tryParse(json['priceOverride']?.toString() ?? '0') ?? 0,
      optionJson: opt,
      product: json['product'] != null
          ? Product.fromJson(Map<String, dynamic>.from(json['product']))
          : null, // ✅ thêm parse product
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'priceOverride': priceOverride,
        'optionJson': optionJson,
        if (product != null) 'product': product!.toJson(),
      };
}

/// 🛍️ Sản phẩm chính
class Product {
  final String id;
  final String name;
  final double price;
  final double finalPrice;
  final double? compareAt;
  final String? shortDesc;
  final String? longDesc;
  final String? brandName;
  final String? categoryName;
  final List<ProductImage> images;
  final List<ProductVariant> variants;
  final Promotion? appliedPromotion;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.finalPrice,
    this.compareAt,
    this.shortDesc,
    this.longDesc,
    this.brandName,
    this.categoryName,
    this.images = const [],
    this.variants = const [],
    this.appliedPromotion,
  });

  /// 🖼️ Ảnh đại diện
  String get primaryImage => images.isNotEmpty
      ? (images.firstWhere((e) => e.isPrimary,
              orElse: () => images.first)
          .url)
      : 'https://via.placeholder.com/300';

  /// ✅ Biến thể đầu tiên (nếu có)
  ProductVariant? get selectedVariant =>
      variants.isNotEmpty ? variants.first : null;

  /// 💰 Giá hiệu lực (ưu tiên finalPrice hoặc giá override)
  double get effectivePrice =>
      selectedVariant?.priceOverride ?? (finalPrice > 0 ? finalPrice : price);

  /// 🏷️ Có giảm giá không?
  bool get hasDiscount =>
      compareAt != null && compareAt! > effectivePrice;

  /// 🔥 Phần trăm giảm giá
  int get discountPercent =>
      hasDiscount ? ((1 - effectivePrice / compareAt!) * 100).round() : 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final imgs = (json['images'] as List<dynamic>? ?? [])
        .map((i) => ProductImage.fromJson(i))
        .toList();

    final vars = (json['variants'] as List<dynamic>? ?? [])
        .map((v) => ProductVariant.fromJson(v))
        .toList();

    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      finalPrice: (json['finalPrice'] ?? json['price'] ?? 0).toDouble(),
      compareAt: json['compareAt'] != null
          ? (json['compareAt'] as num).toDouble()
          : null,
      shortDesc: json['shortDesc'],
      longDesc: json['longDesc'],
      brandName: json['brand']?['name'],
      categoryName: json['category']?['name'],
      images: imgs,
      variants: vars,
      appliedPromotion: json['appliedPromotion'] != null
          ? Promotion.fromJson(json['appliedPromotion'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'finalPrice': finalPrice,
        'compareAt': compareAt,
        'shortDesc': shortDesc,
        'longDesc': longDesc,
        'brandName': brandName,
        'categoryName': categoryName,
        'images': images.map((e) => e.toJson()).toList(),
        'variants': variants.map((e) => e.toJson()).toList(),
        'appliedPromotion': appliedPromotion?.toJson(),
      };
}
