/// Produk dari katalog (REST API, hanya dibaca).
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.supplier,
    required this.description,
  });

  final int id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final String supplier;
  final String description;

  /// Mendukung dua bentuk JSON: milik sendiri (name, image, supplier)
  /// dan DummyJSON (title, thumbnail, brand).
  factory Product.fromJson(
    Map<String, dynamic> json, {
    double priceMultiplier = 1,
  }) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? json['title'] ?? 'Tanpa nama').toString(),
      category: (json['category'] ?? 'Umum').toString(),
      price: ((json['price'] as num?)?.toDouble() ?? 0) * priceMultiplier,
      imageUrl: (json['image'] ?? json['thumbnail'] ?? '').toString(),
      supplier: (json['supplier'] ?? json['brand'] ?? '-').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}
