/// Satu item di dalam pesanan — disalin dari keranjang saat checkout agar
/// riwayat tidak ikut berubah ketika katalog diperbarui.
class OrderLine {
  const OrderLine({
    required this.productName,
    required this.price,
    required this.quantity,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) {
    return OrderLine(
      productName: json['name'] as String,
      price: (json['price'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
    );
  }

  final String productName;
  final int price;
  final int quantity;

  int get subtotal => price * quantity;
}

class Order {
  const Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.phone,
    required this.email,
    required this.address,
    required this.paymentMethod,
    required this.items,
    required this.placedOn,
    this.status = 'pending',
    this.totalPrice,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? [])
        .map((item) => OrderLine.fromJson(item as Map<String, dynamic>))
        .toList();
    return Order(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      userName: json['name'] as String,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      paymentMethod: json['method'] as String? ?? '',
      items: items,
      // Kolom `placed_on` bertipe DATE, jadi hanya tanggalnya yang tersimpan.
      placedOn: DateTime.tryParse(json['placed_on'] as String? ?? '') ??
          DateTime.now(),
      status: json['payment_status'] as String? ?? 'pending',
      totalPrice: (json['total_price'] as num?)?.toInt(),
    );
  }

  final int id;
  final int userId;
  final String userName;
  final String phone;
  final String email;
  final String address;
  final String paymentMethod;
  final List<OrderLine> items;
  final DateTime placedOn;
  final String status;

  /// Nilai kolom `total_price` apa adanya. Dipakai sebagai sumber utama
  /// karena itulah angka yang tercatat saat checkout.
  final int? totalPrice;

  int get total =>
      totalPrice ?? items.fold(0, (sum, item) => sum + item.subtotal);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  String get reference => 'ABD-${id.toString().padLeft(4, '0')}';
}
