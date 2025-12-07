class ProductImage {
  final String id;
  final String url;
  final bool isPrimary;

  ProductImage({
    required this.id,
    required this.url,
    required this.isPrimary,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] ?? '',
      url: json['url'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'isPrimary': isPrimary,
      };
}
