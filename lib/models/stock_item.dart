/// Barang yang ada di stok toko (disimpan di SQLite).
class StockItem {
  const StockItem({
    this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.quantity,
    required this.sellPrice,
    required this.updatedAt,
  });

  final int? id;
  final int productId;
  final String name;
  final String category;
  final String imageUrl;
  final int quantity;
  final double sellPrice;
  final DateTime updatedAt;

  StockItem copyWith({
    int? id,
    int? quantity,
    double? sellPrice,
    DateTime? updatedAt,
  }) {
    return StockItem(
      id: id ?? this.id,
      productId: productId,
      name: name,
      category: category,
      imageUrl: imageUrl,
      quantity: quantity ?? this.quantity,
      sellPrice: sellPrice ?? this.sellPrice,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory StockItem.fromMap(Map<String, Object?> map) {
    return StockItem(
      id: map['id'] as int?,
      productId: map['product_id'] as int,
      name: map['nama'] as String,
      category: map['kategori'] as String,
      imageUrl: map['image_url'] as String,
      quantity: map['jumlah'] as int,
      sellPrice: (map['harga_jual'] as num).toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'nama': name,
      'kategori': category,
      'image_url': imageUrl,
      'jumlah': quantity,
      'harga_jual': sellPrice,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }
}
