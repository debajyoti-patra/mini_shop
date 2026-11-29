import 'product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});
  final Product product;
  final int quantity;
  double get lineTotal => product.discountedPrice * quantity;
  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
  Map<String, dynamic> toJson() => {
    'product': {
      'id': product.id,
      'title': product.title,
      'description': product.description,
      'price': product.price,
      'discountPercentage': product.discountPercentage,
      'rating': product.rating,
      'stock': product.stock,
      'thumbnail': product.thumbnail,
      'images': product.images,
      'category': product.category,
      'brand': product.brand,
    },
    'quantity': quantity,
  };
  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(
      Map<String, dynamic>.from(json['product'] as Map),
    ),
    quantity: json['quantity'] as int? ?? 1,
  );
}
