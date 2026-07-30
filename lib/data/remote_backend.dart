import '../models/app_user.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/auth_api.dart';
import '../services/cart_api.dart';
import '../services/order_api.dart';
import '../services/product_api.dart';
import 'app_backend.dart';

/// Backend sungguhan: seluruh data diambil dan disimpan di database
/// `food_db` lewat endpoint JSON di `backend/public/api/`.
class RemoteBackend implements AppBackend {
  const RemoteBackend();

  @override
  Future<List<Product>> loadProducts() {
    return _guard(() => ProductApi.fetchProducts());
  }

  @override
  Future<AppUser> login({required String email, required String password}) {
    return _guard(() => AuthApi.login(email: email, password: password));
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) {
    return _guard(
      () => AuthApi.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
  }

  @override
  Future<List<AppUser>> loadUsers(int adminId) {
    return _guard(() => AuthApi.fetchUsers(adminId));
  }

  @override
  Future<AppUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) {
    return _guard(
      () => AuthApi.updateProfile(
        userId: userId,
        name: name,
        email: email,
        phone: phone,
        address: address,
      ),
    );
  }

  @override
  Future<List<CartLine>> loadCart(int userId) {
    return _guard(() => CartApi.fetch(userId));
  }

  @override
  Future<List<CartLine>> addToCart({
    required int userId,
    required Product product,
    required int quantity,
  }) {
    return _guard(
      () => CartApi.add(
        userId: userId,
        productId: product.id,
        quantity: quantity,
      ),
    );
  }

  @override
  Future<List<CartLine>> setCartQuantity({
    required int userId,
    required Product product,
    required int quantity,
  }) {
    return _guard(
      () => CartApi.setQuantity(
        userId: userId,
        productId: product.id,
        quantity: quantity,
      ),
    );
  }

  @override
  Future<List<CartLine>> removeFromCart({
    required int userId,
    required Product product,
  }) {
    return _guard(() => CartApi.remove(userId: userId, productId: product.id));
  }

  @override
  Future<List<Order>> loadOrders(int userId, {bool all = false}) {
    return _guard(() => OrderApi.fetch(userId, all: all));
  }

  @override
  Future<Order> placeOrder({
    required int userId,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String paymentMethod,
  }) {
    return _guard(
      () => OrderApi.placeOrder(
        userId: userId,
        name: name,
        phone: phone,
        email: email,
        address: address,
        paymentMethod: paymentMethod,
      ),
    );
  }

  @override
  Future<Product> createProduct({
    required String name,
    required String category,
    required int price,
    required String image,
  }) {
    return _guard(
      () => ProductApi.createProduct(
        name: name,
        category: category,
        price: price,
        image: image,
      ),
    );
  }

  @override
  Future<Product> updateProduct({
    required Product product,
    required String name,
    required String category,
    required int price,
    required String image,
  }) {
    return _guard(
      () => ProductApi.updateProduct(
        product: product,
        name: name,
        category: category,
        price: price,
        image: image,
      ),
    );
  }

  @override
  Future<void> deleteProduct(Product product) {
    return _guard(() => ProductApi.deleteProduct(product));
  }

  /// Pesan dari server sudah berbahasa Indonesia dan aman ditampilkan;
  /// selain itu jangan sampai detail teknis bocor ke layar.
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (error) {
      throw BackendException(error.message);
    } catch (_) {
      throw const BackendException('Tidak bisa terhubung ke server.');
    }
  }
}
