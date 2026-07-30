import '../config/api_config.dart';
import '../models/order.dart';
import 'api_client.dart';

/// Pesanan di tabel `orders`.
class OrderApi {
  const OrderApi._();

  /// Riwayat pesanan. `all` hanya boleh dipakai akun admin — server menolak
  /// permintaan dari akun biasa dengan 403.
  static Future<List<Order>> fetch(int userId, {bool all = false}) async {
    final response = await ApiClient.send(
      'GET',
      ApiConfig.ordersUri({
        'user_id': '$userId',
        if (all) 'scope': 'all',
      }),
    );
    final orders = response['orders'] as List<dynamic>;
    return orders
        .map((item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Checkout: server merakit pesanan dari isi tabel `cart` lalu
  /// mengosongkannya dalam satu transaksi.
  static Future<Order> placeOrder({
    required int userId,
    required String name,
    required String phone,
    required String email,
    required String address,
    required String paymentMethod,
  }) async {
    final response = await ApiClient.send(
      'POST',
      ApiConfig.ordersUri(),
      body: {
        'user_id': userId,
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'address': address.trim(),
        'method': paymentMethod,
      },
    );
    return Order.fromJson(response['order'] as Map<String, dynamic>);
  }

  static Future<Order> updateStatus({
    required int userId,
    required int orderId,
    required String status,
  }) async {
    final response = await ApiClient.send(
      'PUT',
      ApiConfig.ordersUri(),
      body: {'user_id': userId, 'order_id': orderId, 'payment_status': status},
    );
    return Order.fromJson(response['order'] as Map<String, dynamic>);
  }
}
