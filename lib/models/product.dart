class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.images,
    required this.category,
    required this.brand,
  });
  final int id;
  final String title, description, thumbnail, category, brand;
  final double price, discountPercentage, rating;
  final int stock;
  final List<String> images;
  double get discountedPrice => price * (1 - discountPercentage / 100);

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as int? ?? 0,
    title: json['title'] as String? ?? 'Product',
    description: json['description'] as String? ?? '',
    price: (json['price'] as num? ?? 0).toDouble(),
    discountPercentage: (json['discountPercentage'] as num? ?? 0).toDouble(),
    rating: (json['rating'] as num? ?? 0).toDouble(),
    stock: json['stock'] as int? ?? 0,
    thumbnail: json['thumbnail'] as String? ?? '',
    images: (json['images'] as List? ?? []).whereType<String>().toList(),
    category: json['category'] as String? ?? '',
    brand: json['brand'] as String? ?? '',
  );
}
