import 'cart_item.dart';

class Cart {
  final String id;
  final List<CartItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Cart({
    required this.id,
    required this.items,
    this.createdAt,
    this.updatedAt,
  });

  double get total =>
      items.fold(0, (sum, item) => sum + (item.priceSnap * item.quantity));

  int get totalItems => items.fold(0, (sum, i) => sum + i.quantity);

  factory Cart.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((i) => CartItem.fromJson(i))
        .toList();
    return Cart(
      id: json['id'] ?? '',
      items: list,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }
}
