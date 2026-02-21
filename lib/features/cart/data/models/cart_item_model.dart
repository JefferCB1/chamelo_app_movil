class CartItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final String? variant;
  int quantity;

  CartItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.variant,
    this.quantity = 1,
  });

  double get total => price * quantity;

  CartItemModel copyWith({
    String? productId,
    String? name,
    String? imageUrl,
    double? price,
    String? variant,
    int? quantity,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      variant: variant ?? this.variant,
      quantity: quantity ?? this.quantity,
    );
  }
}
