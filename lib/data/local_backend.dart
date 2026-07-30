import '../models/app_user.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import 'app_backend.dart';
import 'catalog.dart';

/// Salinan [AppBackend] yang seluruhnya berada di memori. Dipakai tes widget
/// supaya bisa jalan tanpa MySQL; aplikasi memakai `RemoteBackend`.
///
/// Aturan mainnya sengaja dibuat sama dengan endpoint PHP — pesan error,
/// batas jumlah, dan urutan pesanan — agar tes tetap bercerita tentang
/// perilaku yang sama.
class LocalBackend implements AppBackend {
  LocalBackend() : _products = List<Product>.of(catalog) {
    _nextProductId = _products.fold(0, (max, p) => p.id > max ? p.id : max) + 1;
  }

  final List<Product> _products;
  final Map<int, String> _passwords = {1: 'admin123'};
  final List<AppUser> _users = [
    AppUser(
      id: 1,
      name: 'Administrator',
      email: 'admin@abdibites.test',
      phone: '081200000000',
      isAdmin: true,
    ),
  ];
  final Map<int, List<CartLine>> _carts = {};
  final List<Order> _orders = [];

  int _nextUserId = 2;
  int _nextOrderId = 1;
  late int _nextProductId;

  List<CartLine> _cartOf(int userId) => _carts.putIfAbsent(userId, () => []);

  List<CartLine> _snapshot(int userId) {
    return _cartOf(userId)
        .map((line) => CartLine(product: line.product, quantity: line.quantity))
        .toList();
  }

  @override
  Future<List<Product>> loadProducts() async => List<Product>.of(_products);

  @override
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized &&
          _passwords[user.id] == password) {
        return user;
      }
    }
    throw const BackendException('Email atau password salah.');
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    if (password != confirmPassword) {
      throw const BackendException('Konfirmasi password tidak sama.');
    }
    final normalized = email.trim().toLowerCase();
    if (_users.any((user) => user.email.toLowerCase() == normalized)) {
      throw const BackendException('Email sudah terdaftar.');
    }

    final user = AppUser(
      id: _nextUserId++,
      name: name.trim(),
      email: normalized,
      phone: phone.trim(),
    );
    _users.add(user);
    _passwords[user.id] = password;
    return user;
  }

  @override
  Future<List<AppUser>> loadUsers(int adminId) async => List<AppUser>.of(_users);

  @override
  Future<AppUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final user = _users.firstWhere(
      (item) => item.id == userId,
      orElse: () => throw const BackendException('Akun tidak ditemukan.'),
    );
    return user.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      address: address.trim(),
    );
  }

  @override
  Future<List<CartLine>> loadCart(int userId) async => _snapshot(userId);

  @override
  Future<List<CartLine>> addToCart({
    required int userId,
    required Product product,
    required int quantity,
  }) async {
    final cart = _cartOf(userId);
    final index = cart.indexWhere((line) => line.product.id == product.id);
    if (index == -1) {
      cart.add(CartLine(product: product, quantity: clampQuantity(quantity)));
    } else {
      cart[index].quantity = clampQuantity(cart[index].quantity + quantity);
    }
    return _snapshot(userId);
  }

  @override
  Future<List<CartLine>> setCartQuantity({
    required int userId,
    required Product product,
    required int quantity,
  }) async {
    final cart = _cartOf(userId);
    final index = cart.indexWhere((line) => line.product.id == product.id);
    if (index != -1) {
      if (quantity <= 0) {
        cart.removeAt(index);
      } else {
        cart[index].quantity = clampQuantity(quantity);
      }
    }
    return _snapshot(userId);
  }

  @override
  Future<List<CartLine>> removeFromCart({
    required int userId,
    required Product product,
  }) async {
    _cartOf(userId).removeWhere((line) => line.product.id == product.id);
    return _snapshot(userId);
  }

  @override
  Future<List<Order>> loadOrders(int userId, {bool all = false}) async {
    if (all) return List<Order>.of(_orders);
    return _orders.where((order) => order.userId == userId).toList();
  }

  @override
  Future<Order> placeOrder({
    required int userId,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String paymentMethod,
  }) async {
    final cart = _cartOf(userId);
    if (cart.isEmpty) {
      throw const BackendException('Keranjang masih kosong.');
    }

    final order = Order(
      id: _nextOrderId++,
      userId: userId,
      userName: name,
      phone: phone,
      email: email,
      address: address,
      paymentMethod: paymentMethod,
      items: cart
          .map(
            (line) => OrderLine(
              productName: line.product.name,
              price: line.product.price,
              quantity: line.quantity,
            ),
          )
          .toList(),
      placedOn: DateTime.now(),
    );
    _orders.insert(0, order);
    cart.clear();
    return order;
  }

  @override
  Future<Product> createProduct({
    required String name,
    required String category,
    required int price,
    required String image,
  }) async {
    final product = Product(
      id: _nextProductId++,
      name: name.trim(),
      category: category,
      price: price,
      image: image.trim(),
    );
    _products.add(product);
    return product;
  }

  @override
  Future<Product> updateProduct({
    required Product product,
    required String name,
    required String category,
    required int price,
    required String image,
  }) async {
    final updated = product.copyWith(
      name: name.trim(),
      category: category,
      price: price,
      image: image.trim(),
    );
    final index = _products.indexWhere((item) => item.id == product.id);
    if (index != -1) _products[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteProduct(Product product) async {
    _products.removeWhere((item) => item.id == product.id);
    for (final cart in _carts.values) {
      cart.removeWhere((line) => line.product.id == product.id);
    }
  }
}
