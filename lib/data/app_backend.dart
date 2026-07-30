import '../models/app_user.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Sumber data yang dipakai [AppStore]. Aplikasi memakai [RemoteBackend]
/// yang berbicara ke MySQL lewat `backend/public/api/`; tes widget memakai
/// [LocalBackend] supaya bisa jalan tanpa server.
abstract class AppBackend {
  Future<List<Product>> loadProducts();

  Future<AppUser> login({required String email, required String password});

  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  });

  /// Daftar akun untuk dasbor admin. Hanya boleh dipanggil dengan
  /// [adminId] milik akun admin.
  Future<List<AppUser>> loadUsers(int adminId);

  Future<AppUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String address,
  });

  Future<List<CartLine>> loadCart(int userId);

  Future<List<CartLine>> addToCart({
    required int userId,
    required Product product,
    required int quantity,
  });

  /// Menetapkan jumlah persis; `quantity` 0 atau kurang menghapus barisnya.
  Future<List<CartLine>> setCartQuantity({
    required int userId,
    required Product product,
    required int quantity,
  });

  Future<List<CartLine>> removeFromCart({
    required int userId,
    required Product product,
  });

  Future<List<Order>> loadOrders(int userId, {bool all = false});

  Future<Order> placeOrder({
    required int userId,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String paymentMethod,
  });

  Future<Product> createProduct({
    required String name,
    required String category,
    required int price,
    required String image,
  });

  Future<Product> updateProduct({
    required Product product,
    required String name,
    required String category,
    required int price,
    required String image,
  });

  Future<void> deleteProduct(Product product);
}

/// Kegagalan yang pesannya layak ditampilkan apa adanya ke pengguna.
class BackendException implements Exception {
  const BackendException(this.message);

  final String message;

  @override
  String toString() => message;
}
