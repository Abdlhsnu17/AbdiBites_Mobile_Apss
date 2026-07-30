import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'app_feedback.dart';
import 'product_image.dart';
import 'quantity_stepper.dart';
import 'status_pill.dart';

/// Menambah produk ke keranjang lalu memberi umpan balik — satu jalur untuk
/// semua tombol "tambah" di aplikasi.
Future<void> addProductToCart(
  BuildContext context,
  Product product, {
  int quantity = 1,
}) {
  final scope = AppScope.of(context);
  return runStoreAction(
    context,
    scope,
    () => scope.store.addToCart(product, quantity: quantity),
    successMessage: '${product.name} masuk keranjang.',
    successIcon: Icons.shopping_bag_rounded,
  );
}

/// Pratinjau produk — padanan `quick_view.php` di web.
void showProductSheet(BuildContext context, Product product) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ProductSheet(product: product),
  );
}

class _ProductSheet extends StatefulWidget {
  const _ProductSheet({required this.product});

  final Product product;

  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<_ProductSheet> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final total = product.price * quantity;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: ProductImage(product: product, padding: AppSpacing.xl),
            ),
            const SizedBox(height: AppSpacing.lg),
            StatusPill(
              label: categoryLabel(product.category),
              icon: categoryIcon(product.category),
              foreground: AppColors.brandDark,
              background: AppColors.brandTint,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(product.name, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              rupiah(product.price),
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Text('Jumlah', style: theme.textTheme.titleSmall),
                const Spacer(),
                QuantityStepper(
                  quantity: quantity,
                  onDecrease: () =>
                      setState(() => quantity = clampQuantity(quantity - 1)),
                  onIncrease: () =>
                      setState(() => quantity = clampQuantity(quantity + 1)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () {
                // Tambah dulu, tutup belakangan — setelah `pop` context
                // lembar ini sudah tidak bisa mencari `AppScope`.
                addProductToCart(context, product, quantity: quantity);
                Navigator.of(context).pop();
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_shopping_cart_rounded, size: 20),
                  const SizedBox(width: AppSpacing.md),
                  Flexible(
                    child: Text(
                      'Tambah · ${rupiah(total)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
