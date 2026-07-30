/// Satu produk katalog — cerminan tabel `products` di
/// `backend/database/schema.sql`.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.imageUrl,
  });

  final int id;
  final String name;

  /// Nilai apa adanya dari kolom `category`, mis. `yummy drinks`.
  final String category;

  /// Rupiah, bilangan bulat — sama seperti kolom `price`.
  final int price;

  /// Nama berkas di `backend/public/assets/uploads/`.
  final String image;
  final String? imageUrl;

  String get assetPath => 'backend/public/assets/uploads/$image';
  bool get hasRemoteImage => imageUrl != null && imageUrl!.isNotEmpty;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toInt(),
      image: json['image'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'image': image,
    };
  }

  Product copyWith({
    String? name,
    String? category,
    int? price,
    String? image,
    String? imageUrl,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      image: image ?? this.image,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
