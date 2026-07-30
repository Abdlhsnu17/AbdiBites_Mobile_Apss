import '../config/api_config.dart';
import '../models/product.dart';
import 'api_client.dart';

class ProductApi {
  const ProductApi._();

  static Future<List<Product>> fetchProducts() async {
    final response = await ApiClient.send('GET', ApiConfig.productsUri());
    final products = response['products'] as List<dynamic>;
    return products
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<Product> createProduct({
    required String name,
    required String category,
    required int price,
    required String image,
  }) async {
    final response = await ApiClient.send(
      'POST',
      ApiConfig.productsUri(),
      body: {
        'name': name,
        'category': category,
        'price': price,
        'image': image,
      },
    );
    return Product.fromJson(response['product'] as Map<String, dynamic>);
  }

  static Future<Product> updateProduct({
    required Product product,
    required String name,
    required String category,
    required int price,
    required String image,
  }) async {
    final response = await ApiClient.send(
      'PUT',
      ApiConfig.productsUri({'id': '${product.id}'}),
      body: {
        'id': product.id,
        'name': name,
        'category': category,
        'price': price,
        'image': image,
      },
    );
    return Product.fromJson(response['product'] as Map<String, dynamic>);
  }

  static Future<void> deleteProduct(Product product) async {
    await ApiClient.send(
      'DELETE',
      ApiConfig.productsUri({'id': '${product.id}'}),
    );
  }
}
