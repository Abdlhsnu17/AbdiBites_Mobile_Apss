import '../data/app_backend.dart';
import '../data/catalog.dart';
import '../models/app_user.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Cermin data yang sedang ditampilkan di layar. Sumber kebenarannya ada di
/// [backend] — setiap perubahan dikirim ke sana dulu, baru salinan di sini
/// disegarkan dari balasannya.
class AppStore {
  AppStore(this.backend) : products = List<Product>.of(catalog);

  final AppBackend backend;

  final List<Product> products;
  final List<CartLine> cart = [];
  final List<Order> orders = [];

  /// Hanya terisi kalau yang masuk akun admin — dipakai dasbor.
  final List<AppUser> users = [];
  AppUser? currentUser;

  bool get signedIn => currentUser != null;

  /// Katalog dari server. Kalau server mati, katalog seed di
  /// `data/catalog.dart` tetap dipakai supaya app masih bisa dibuka.
  Future<void> loadProducts() async {
    try {
      replaceProducts(await backend.loadProducts());
    } on BackendException {
      // Biarkan katalog seed yang sudah ada.
    }
  }

  Future<void> login(String email, String password) async {
    final user = await backend.login(email: email, password: password);
    await _startSession(user);
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final user = await backend.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
    );
    await _startSession(user);
  }

  /// Keranjang dan riwayat milik user diambil begitu sesi dimulai, jadi
  /// pesanan yang dibuat di website ikut terlihat di app.
  Future<void> _startSession(AppUser user) async {
    currentUser = user;
    await refreshUserData();
  }

  Future<void> refreshUserData() async {
    final user = currentUser;
    if (user == null) return;
    _replaceCart(await backend.loadCart(user.id));
    _replaceOrders(await backend.loadOrders(user.id, all: user.isAdmin));
    users.clear();
    if (user.isAdmin) {
      users.addAll(await backend.loadUsers(user.id));
    }
  }

  void logout() {
    currentUser = null;
    cart.clear();
    orders.clear();
    users.clear();
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final user = currentUser;
    if (user == null) return;
    _replaceCart(
      await backend.addToCart(
        userId: user.id,
        product: product,
        quantity: quantity,
      ),
    );
  }

  Future<void> setQuantity(Product product, int quantity) async {
    final user = currentUser;
    if (user == null) return;
    _replaceCart(
      await backend.setCartQuantity(
        userId: user.id,
        product: product,
        quantity: quantity,
      ),
    );
  }

  Future<void> removeFromCart(Product product) async {
    final user = currentUser;
    if (user == null) return;
    _replaceCart(
      await backend.removeFromCart(userId: user.id, product: product),
    );
  }

  /// Jumlah produk yang sudah masuk keranjang, `0` bila belum ada.
  int quantityOf(Product product) {
    for (final line in cart) {
      if (line.product.id == product.id) return line.quantity;
    }
    return 0;
  }

  int get cartTotal => cart.fold(0, (total, line) => total + line.subtotal);

  /// Total potong per item, bukan per baris — dipakai badge navigasi.
  int get cartItemCount => cart.fold(0, (total, line) => total + line.quantity);

  void replaceProducts(List<Product> nextProducts) {
    products
      ..clear()
      ..addAll(nextProducts);
  }

  void upsertProduct(Product product) {
    final index = products.indexWhere((item) => item.id == product.id);
    if (index == -1) {
      products.add(product);
    } else {
      products[index] = product;
    }

    for (var i = 0; i < cart.length; i++) {
      final line = cart[i];
      if (line.product.id == product.id) {
        cart[i] = CartLine(product: product, quantity: line.quantity);
      }
    }
  }

  void removeProduct(Product product) {
    products.removeWhere((item) => item.id == product.id);
    cart.removeWhere((line) => line.product.id == product.id);
  }

  /// Menyimpan menu dari panel admin. [product] kosong berarti menu baru.
  Future<Product> saveProduct({
    Product? product,
    required String name,
    required String category,
    required int price,
    required String image,
  }) async {
    final saved = product == null
        ? await backend.createProduct(
            name: name,
            category: category,
            price: price,
            image: image,
          )
        : await backend.updateProduct(
            product: product,
            name: name,
            category: category,
            price: price,
            image: image,
          );
    upsertProduct(saved);
    return saved;
  }

  Future<void> deleteProduct(Product product) async {
    await backend.deleteProduct(product);
    removeProduct(product);
  }

  Future<Order> placeOrder({
    required String name,
    required String phone,
    required String email,
    required String address,
    required String paymentMethod,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw const BackendException('Silakan masuk lebih dulu.');
    }

    final order = await backend.placeOrder(
      userId: user.id,
      name: name,
      phone: phone,
      email: email,
      address: address,
      paymentMethod: paymentMethod,
    );

    // Server sudah mengosongkan tabel `cart` sebagai bagian dari checkout.
    cart.clear();
    orders.insert(0, order);
    user.copyWith(name: name, phone: phone, email: email, address: address);
    return order;
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String email,
    required String address,
  }) async {
    final user = currentUser;
    if (user == null) return;
    currentUser = await backend.updateProfile(
      userId: user.id,
      name: name,
      email: email,
      phone: phone,
      address: address,
    );
  }

  void _replaceCart(List<CartLine> lines) {
    cart
      ..clear()
      ..addAll(lines);
  }

  void _replaceOrders(List<Order> nextOrders) {
    orders
      ..clear()
      ..addAll(nextOrders);
  }
}
