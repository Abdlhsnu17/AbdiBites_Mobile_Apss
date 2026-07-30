import '../config/api_config.dart';
import '../models/cart_line.dart';
import '../models/product.dart';
import 'api_client.dart';

/// Keranjang di tabel `cart`. Setiap endpoint membalas isi keranjang
/// terbaru, jadi state di app selalu ikut apa yang tersimpan di MySQL.
class CartApi {
  const CartApi._();

  static Future<List<CartLine>> fetch(int userId) {
    return _send('GET', ApiConfig.cartUri({'user_id': '$userId'}));
  }

  static Future<List<CartLine>> add({
    required int userId,
    required int productId,
    int quantity = 1,
  }) {
    return _send(
      'POST',
      ApiConfig.cartUri(),
      body: {'user_id': userId, 'pid': productId, 'quantity': quantity},
    );
  }

  /// Menetapkan jumlah persis; `quantity` 0 atau kurang menghapus barisnya.
  static Future<List<CartLine>> setQuantity({
    required int userId,
    required int productId,
    required int quantity,
  }) {
    return _send(
      'PUT',
      ApiConfig.cartUri(),
      body: {'user_id': userId, 'pid': productId, 'quantity': quantity},
    );
  }

  static Future<List<CartLine>> remove({
    required int userId,
    required int productId,
  }) {
    return _send(
      'DELETE',
      ApiConfig.cartUri({'user_id': '$userId', 'pid': '$productId'}),
    );
  }

  static Future<List<CartLine>> clear(int userId) {
    return _send('DELETE', ApiConfig.cartUri({'user_id': '$userId'}));
  }

  static Future<List<CartLine>> _send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    final response = await ApiClient.send(method, uri, body: body);
    final lines = response['lines'] as List<dynamic>;
    return lines
        .map((item) => _lineFromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Baris `cart` menyimpan salinan nama, harga, dan gambar produk saat
  /// dimasukkan, jadi produk keranjang dibentuk dari kolom-kolom itu.
  static CartLine _lineFromJson(Map<String, dynamic> json) {
    return CartLine(
      product: Product(
        id: (json['pid'] as num).toInt(),
        name: json['name'] as String,
        category: '',
        price: (json['price'] as num).toInt(),
        image: json['image'] as String,
        imageUrl: json['image_url'] as String?,
      ),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}
