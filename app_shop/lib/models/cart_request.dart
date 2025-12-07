class CartRequest {
  final String productId;
  final String variantId;
  final int quantity;

  CartRequest({
    required this.productId,
    required this.variantId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'variantId': variantId,
        'quantity': quantity,
      };
}
