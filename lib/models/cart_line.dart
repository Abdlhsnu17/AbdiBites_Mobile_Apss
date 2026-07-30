import 'product.dart';

/// Satu baris keranjang: produk plus jumlahnya.
class CartLine {
  CartLine({required this.product, required this.quantity});

  final Product product;
  int quantity;

  int get subtotal => product.price * quantity;
}
