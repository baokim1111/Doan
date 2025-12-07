import 'product.dart';

class CartItem {
  final String id;
  final ProductVariant variant;
  final Product product;
  int quantity;
  final double priceSnap;

  CartItem({
    required this.id,
    required this.variant,
    required this.product,
    required this.quantity,
    required this.priceSnap,
  });

  double get total => quantity * priceSnap;
  String get productName => product.name;
  String get productImage => product.primaryImage;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final variantJson = json['variant'] ?? {};
    return CartItem(
      id: json['id'] ?? '',
      quantity: json['quantity'] ?? 1,
      priceSnap: (json['priceSnap'] ?? 0).toDouble(),
      variant: ProductVariant.fromJson(variantJson),
      product: Product.fromJson(variantJson['product'] ?? {}),
    );
  }
}
