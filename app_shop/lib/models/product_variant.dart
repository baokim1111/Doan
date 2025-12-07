import 'dart:convert';
import 'product.dart';

/// 🧩 Model Inventory (đồng bộ với bảng Inventory trong backend LATN)
class Inventory {
  final String id;
  final int stockOnHand;
  final int stockReserved;

  Inventory({
    required this.id,
    required this.stockOnHand,
    required this.stockReserved,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      id: json['id'] ?? '',
      stockOnHand: (json['stockOnHand'] is num)
          ? (json['stockOnHand'] as num).toInt()
          : int.tryParse(json['stockOnHand']?.toString() ?? '0') ?? 0,
      stockReserved: (json['stockReserved'] is num)
          ? (json['stockReserved'] as num).toInt()
          : int.tryParse(json['stockReserved']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'stockOnHand': stockOnHand,
        'stockReserved': stockReserved,
      };

  int get availableStock => stockOnHand - stockReserved;
}

/// 🧩 Model ProductVariant (biến thể sản phẩm)
class ProductVariant {
  final String id;
  final String sku;
  final Map<String, dynamic>? optionJson;
  final double? priceOverride;
  final Inventory? inventory;
  final Product? product; // ✅ liên kết đến Product cha
  final int stock; // tổng tồn khả dụng

  ProductVariant({
    required this.id,
    required this.sku,
    this.optionJson,
    this.priceOverride,
    this.inventory,
    this.product,
    required this.stock,
  });

  /// 🎨 Lấy màu từ optionJson
  String get color =>
      optionJson?['color'] ??
      optionJson?['Color'] ??
      optionJson?['màu'] ??
      '';

  /// 📏 Lấy size từ optionJson
  String get size =>
      optionJson?['size'] ??
      optionJson?['Size'] ??
      optionJson?['kích thước'] ??
      '';

  /// ⚠️ Hết hàng?
  bool get isOutOfStock => stock <= 0;

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    // ✅ Parse optionJson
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

    // ✅ Parse inventory
    Inventory? inv;
    int stockCount = 0;
    if (json['inventory'] != null && json['inventory'] is Map) {
      inv = Inventory.fromJson(Map<String, dynamic>.from(json['inventory']));
      stockCount = inv.availableStock;
    } else {
      stockCount = (json['stock'] is num)
          ? (json['stock'] as num).toInt()
          : int.tryParse(json['stock']?.toString() ?? '0') ?? 0;
    }

    // ✅ Parse product (nếu API trả về)
    Product? prod;
    if (json['product'] != null && json['product'] is Map) {
      prod = Product.fromJson(Map<String, dynamic>.from(json['product']));
    }

    return ProductVariant(
      id: json['id'] ?? '',
      sku: json['sku'] ?? '',
      optionJson: opt,
      priceOverride: (json['priceOverride'] is num)
          ? (json['priceOverride'] as num).toDouble()
          : double.tryParse(json['priceOverride']?.toString() ?? '0') ?? 0,
      inventory: inv,
      product: prod,
      stock: stockCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'optionJson': optionJson,
        'priceOverride': priceOverride,
        'inventory': inventory?.toJson(),
        'product': product?.toJson(),
        'stock': stock,
      };
}
